using System.Data;
using CoffeeShop.Api.Data;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;
namespace CoffeeShop.Api.Services;

public class InventoryService(AppDbContext db, TimeProvider clock)
{
    private DateTime Now => clock.GetUtcNow().UtcDateTime;
    public static void Quantity(decimal value, bool zero = false)
    {
        if (value < (zero ? 0 : 0.001m) || value > 999999999999.999m || decimal.Round(value,3) != value)
            throw BusinessException.Bad("INVALID_QUANTITY", "Số lượng tối đa 3 chữ số thập phân và không được âm.");
    }
    private async Task<Ingredient> LockIngredient(int id, CancellationToken ct)
    {
        var rows = await db.Ingredients.FromSqlInterpolated($"SELECT * FROM Ingredients WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        return rows.SingleOrDefault() ?? throw BusinessException.Missing();
    }
    private void Move(Ingredient ingredient, decimal delta, string type, string reference, string userId)
    {
        var balance = ingredient.StockQuantity + delta;
        Quantity(balance, true);
        ingredient.StockQuantity = balance; ingredient.Version++;
        db.StockMovements.Add(new StockMovement { IngredientId = ingredient.Id, DeltaQuantity = delta, BalanceAfter = balance,
            Type = type, ReferenceCode = reference, CreatedAt = Now, CreatedById = userId });
    }
    public async Task<List<Ingredient>> Ingredients(CancellationToken ct) => await db.Ingredients.AsNoTracking().Where(i=>i.IsTracked).OrderBy(i => i.Name).ToListAsync(ct);
    public async Task<Ingredient> SaveIngredient(int? id, IngredientRequest request, CancellationToken ct)
    {
        Quantity(request.ReorderLevel, true);
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var row = id is int key ? await LockIngredient(key, ct) : new Ingredient();
        if(!row.IsTracked) throw BusinessException.Bad("INGREDIENT_UNTRACKED","Nguyên liệu không còn được theo dõi.");
        if (id is not null && request.ExpectedVersion != row.Version) throw BusinessException.Conflict("INGREDIENT_CHANGED");
        var unit = BusinessRules.Text(request.Unit);
        if (id is not null && unit != row.Unit && (row.StockQuantity != 0 || await db.RecipeLines.AnyAsync(r => r.IngredientId == id, ct) || await db.StockMovements.AnyAsync(m => m.IngredientId == id, ct)))
            throw BusinessException.Bad("UNIT_IN_USE", "Nguyên liệu đã có tồn/công thức/giao dịch không thể đổi đơn vị tính.");
        if (!request.IsActive && await db.RecipeLines.AnyAsync(r => r.IngredientId == id, ct))
            throw BusinessException.Bad("INGREDIENT_IN_USE", "Hãy gỡ nguyên liệu khỏi công thức trước khi ngừng sử dụng.");
        row.Name = BusinessRules.Text(request.Name); row.Unit = unit; row.ReorderLevel = request.ReorderLevel; row.IsActive = request.IsActive;
        if (id is null) db.Ingredients.Add(row); else row.Version++;
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return row;
    }
    public async Task<object> Recipe(int productId, CancellationToken ct)
    {
        var product = await db.Products.AsNoTracking().SingleOrDefaultAsync(p => p.Id == productId, ct) ?? throw BusinessException.Missing();
        var items = await (from r in db.RecipeLines.AsNoTracking() join i in db.Ingredients on r.IngredientId equals i.Id
            where r.ProductId == productId orderby i.Name select new { r.IngredientId, name = i.Name, i.Unit, r.Quantity, i.IsActive }).ToListAsync(ct);
        return new { productId, productName = product.Name, items };
    }
    public async Task<object> SaveRecipe(int productId, RecipeRequest request, CancellationToken ct)
    {
        if (request.Items.Select(i => i.IngredientId).Distinct().Count() != request.Items.Count) throw BusinessException.Bad("DUPLICATE_INGREDIENT", "Nguyên liệu trong công thức không được trùng.");
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var product = await db.Products.FromSqlInterpolated($"SELECT * FROM Products WHERE Id={productId} FOR UPDATE").ToListAsync(ct);
        if (product.Count == 0) throw BusinessException.Missing();
        foreach (var line in request.Items.OrderBy(i => i.IngredientId))
        {
            Quantity(line.Quantity);
            var ingredient=await LockIngredient(line.IngredientId,ct);
            if (!ingredient.IsActive || !ingredient.IsTracked) throw BusinessException.Bad("INGREDIENT_INACTIVE", "Nguyên liệu đã ngừng sử dụng.");
        }
        db.RecipeLines.RemoveRange(await db.RecipeLines.Where(r => r.ProductId == productId).ToListAsync(ct));
        await db.SaveChangesAsync(ct);
        db.RecipeLines.AddRange(request.Items.Select(i => new RecipeLine { ProductId = productId, IngredientId = i.IngredientId, Quantity = i.Quantity }));
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return await Recipe(productId, ct);
    }
    // Caller owns the order transaction. Lock product recipes, then ingredient rows
    // in ascending ID order. All deduction and state transitions commit together.
    public async Task DeductForSubmission(Order order, List<OrderItem> items, string userId, CancellationToken ct)
    {
        var productIds = items.Select(i => i.ProductId).Distinct().OrderBy(i => i).ToList();
        foreach (var id in productIds) await db.Products.FromSqlInterpolated($"SELECT * FROM Products WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        var recipes = await db.RecipeLines.Where(r => productIds.Contains(r.ProductId)).ToListAsync(ct);
        foreach (var productId in productIds)
        {
            var product = await db.Products.SingleAsync(p => p.Id == productId, ct);
            if (!product.IsActive || !product.IsAvailable || !await db.Categories.AnyAsync(c => c.Id == product.CategoryId && c.IsActive, ct))
                throw BusinessException.Bad("PRODUCT_UNAVAILABLE", $"Món {product.Name} đang ngừng bán.");
            if (!recipes.Any(r => r.ProductId == productId))
                throw BusinessException.Bad("RECIPE_REQUIRED", $"Món {product.Name} chưa có công thức. Quản lý cần khai báo công thức trước khi bán.");
        }
        var needs = recipes.GroupBy(r => r.IngredientId).ToDictionary(g => g.Key,
            g => g.Sum(r => r.Quantity * items.Where(i => i.ProductId == r.ProductId && !i.StockDeducted).Sum(i => i.Quantity)));
        foreach (var (id, amount) in needs.OrderBy(n => n.Key))
        {
            if (amount == 0) continue;
            var ingredient = await LockIngredient(id, ct);
            if (!ingredient.IsActive || !ingredient.IsTracked || ingredient.StockQuantity < amount)
                throw BusinessException.Bad("INSUFFICIENT_STOCK", $"Không đủ nguyên liệu {ingredient.Name}: cần {amount:0.###} {ingredient.Unit}, tồn {ingredient.StockQuantity:0.###} {ingredient.Unit}, thiếu {Math.Max(0, amount-ingredient.StockQuantity):0.###} {ingredient.Unit}." + (!ingredient.IsActive ? " Nguyên liệu đã ngừng sử dụng." : ""));
            Move(ingredient, -amount, "Sale", order.Code, userId);
        }
        foreach(var item in items.Where(i=>!i.StockDeducted))
            db.OrderItemStocks.AddRange(recipes.Where(r=>r.ProductId==item.ProductId).Select(r=>new OrderItemStock {
                OrderItemId=item.Id,IngredientId=r.IngredientId,Quantity=r.Quantity*item.Quantity }));
        items.ForEach(i => i.StockDeducted = true);
    }
    public async Task<bool> ReturnCancelledItem(Order order,OrderItem item,string userId,CancellationToken ct)
    {
        var rows=await db.OrderItemStocks.Where(s=>s.OrderItemId==item.Id).OrderBy(s=>s.IngredientId).ToListAsync(ct);
        if(item.StockReturned || rows.Count==0)return false;
        foreach(var row in rows)
        {
            var ingredient=await LockIngredient(row.IngredientId,ct);
            Move(ingredient,row.Quantity,"Return",order.Code,userId);
        }
        return true;
    }
    public async Task<object> Receipts(CancellationToken ct, int page = 1)
    {
        page = Math.Max(1,page);
        return new { items = await db.GoodsReceipts.AsNoTracking().OrderByDescending(r => r.Id).Skip((page-1)*20).Take(20).ToListAsync(ct), page, pageSize = 20, totalCount = await db.GoodsReceipts.CountAsync(ct) };
    }
    public async Task<object> Receipt(int id, CancellationToken ct)
    {
        var doc = await db.GoodsReceipts.AsNoTracking().SingleOrDefaultAsync(r => r.Id == id, ct) ?? throw BusinessException.Missing();
        var items = await (from r in db.GoodsReceiptItems join i in db.Ingredients on r.IngredientId equals i.Id
            where r.GoodsReceiptId == id select new { r.IngredientId, name = i.Name, i.Unit, r.Quantity, r.UnitCost }).ToListAsync(ct);
        return new { doc.Id, doc.Code, doc.Status, doc.Note, doc.Version, doc.CreatedAt, doc.ConfirmedAt, items };
    }
    public async Task<object> CreateReceipt(GoodsReceiptRequest request, string userId, CancellationToken ct)
    {
        if (request.Items.Count == 0 || request.Items.Select(i => i.IngredientId).Distinct().Count() != request.Items.Count)
            throw BusinessException.Bad("INVALID_LINES", "Phiếu cần ít nhất một nguyên liệu và không trùng dòng.");
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        foreach (var line in request.Items.OrderBy(i => i.IngredientId))
        {
            Quantity(line.Quantity); ShiftService.NonNegativeMoney(line.UnitCost);
            if (!(await LockIngredient(line.IngredientId, ct)).IsActive) throw BusinessException.Bad("INGREDIENT_INACTIVE", "Nguyên liệu đã ngừng sử dụng.");
        }
        var doc = new GoodsReceipt { Code = "NK"+Guid.NewGuid().ToString("N")[..20], Note = request.Note?.Trim(), CreatedById = userId, CreatedAt = Now };
        db.GoodsReceipts.Add(doc); await db.SaveChangesAsync(ct);
        db.GoodsReceiptItems.AddRange(request.Items.Select(i => new GoodsReceiptItem { GoodsReceiptId = doc.Id, IngredientId = i.IngredientId, Quantity = i.Quantity, UnitCost = i.UnitCost }));
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return await Receipt(doc.Id, ct);
    }
    public async Task<object> ConfirmReceipt(int id, long version, string userId, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var docs = await db.GoodsReceipts.FromSqlInterpolated($"SELECT * FROM GoodsReceipts WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        var doc = docs.SingleOrDefault() ?? throw BusinessException.Missing();
        if (doc.Status != "Draft" || doc.Version != version) throw BusinessException.Conflict("DOCUMENT_CHANGED");
        var items = await db.GoodsReceiptItems.Where(i => i.GoodsReceiptId == id).OrderBy(i => i.IngredientId).ToListAsync(ct);
        if (items.Count == 0) throw BusinessException.Bad("EMPTY_RECEIPT", "Phiếu nhập chưa có nguyên liệu.");
        foreach (var line in items)
        {
            var ingredient = await LockIngredient(line.IngredientId, ct);
            if (!ingredient.IsActive) throw BusinessException.Bad("INGREDIENT_INACTIVE", "Nguyên liệu đã ngừng sử dụng.");
            Move(ingredient, line.Quantity, "Receipt", doc.Code, userId);
        }
        doc.Status = "Confirmed"; doc.Version++; doc.ConfirmedAt = Now; doc.ConfirmedById = userId;
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return await Receipt(id, ct);
    }
    public async Task<object> Stocktakes(CancellationToken ct, int page = 1)
    {
        page = Math.Max(1,page);
        return new { items = await db.Stocktakes.AsNoTracking().OrderByDescending(r => r.Id).Skip((page-1)*20).Take(20).ToListAsync(ct), page, pageSize = 20, totalCount = await db.Stocktakes.CountAsync(ct) };
    }
    public async Task<object> Stocktake(int id, CancellationToken ct)
    {
        var doc = await db.Stocktakes.AsNoTracking().SingleOrDefaultAsync(r => r.Id == id, ct) ?? throw BusinessException.Missing();
        var items = await (from r in db.StocktakeItems join i in db.Ingredients on r.IngredientId equals i.Id
            where r.StocktakeId == id select new { r.IngredientId, name = i.Name, i.Unit, r.ExpectedQuantity, r.CountedQuantity,
                difference = r.CountedQuantity-r.ExpectedQuantity, r.IngredientVersion }).ToListAsync(ct);
        return new { doc.Id, doc.Code, doc.Status, doc.Note, doc.Version, doc.CreatedAt, doc.ConfirmedAt, items };
    }
    public async Task<object> SaveStocktake(int? id, StocktakeRequest request, string userId, CancellationToken ct)
    {
        if (request.Items.Count == 0 || request.Items.Select(i => i.IngredientId).Distinct().Count() != request.Items.Count)
            throw BusinessException.Bad("INVALID_LINES", "Phiếu kiểm kê cần nguyên liệu và không trùng dòng.");
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        Stocktake doc;
        if (id is int key)
        {
            var docs = await db.Stocktakes.FromSqlInterpolated($"SELECT * FROM Stocktakes WHERE Id={key} FOR UPDATE").ToListAsync(ct);
            doc = docs.SingleOrDefault() ?? throw BusinessException.Missing();
            if (doc.Status != "Draft" || doc.Version != request.ExpectedVersion) throw BusinessException.Conflict("DOCUMENT_CHANGED");
            doc.Version++;
        }
        else { doc = new Stocktake { Code = "KK"+Guid.NewGuid().ToString("N")[..20], CreatedById = userId, CreatedAt = Now }; db.Stocktakes.Add(doc); }
        doc.Note = request.Note?.Trim(); await db.SaveChangesAsync(ct);
        var existing = await db.StocktakeItems.Where(i => i.StocktakeId == doc.Id).ToListAsync(ct);
        if (id is not null && !existing.Select(i => i.IngredientId).Order().SequenceEqual(request.Items.Select(i => i.IngredientId).Order()))
            throw BusinessException.Bad("FIXED_LINES", "Không đổi danh sách nguyên liệu của phiếu đã lập.");
        foreach (var line in request.Items.OrderBy(i => i.IngredientId))
        {
            Quantity(line.CountedQuantity, true);
            var ingredient = await LockIngredient(line.IngredientId, ct);
            var current = existing.SingleOrDefault(i => i.IngredientId == line.IngredientId);
            if (current is null) db.StocktakeItems.Add(new StocktakeItem { StocktakeId = doc.Id, IngredientId = ingredient.Id,
                ExpectedQuantity = ingredient.StockQuantity, IngredientVersion = ingredient.Version, CountedQuantity = line.CountedQuantity });
            else current.CountedQuantity = line.CountedQuantity;
        }
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return await Stocktake(doc.Id, ct);
    }
    public async Task<object> ConfirmStocktake(int id, long version, string userId, bool refresh, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var docs = await db.Stocktakes.FromSqlInterpolated($"SELECT * FROM Stocktakes WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        var doc = docs.SingleOrDefault() ?? throw BusinessException.Missing();
        if (doc.Status != "Draft" || doc.Version != version) throw BusinessException.Conflict("DOCUMENT_CHANGED");
        var items = await db.StocktakeItems.Where(i => i.StocktakeId == id).OrderBy(i => i.IngredientId).ToListAsync(ct);
        if (items.Count == 0) throw BusinessException.Bad("EMPTY_STOCKTAKE", "Phiếu kiểm kê chưa có nguyên liệu.");
        foreach (var line in items)
        {
            var ingredient = await LockIngredient(line.IngredientId, ct);
            if (refresh) { line.ExpectedQuantity = ingredient.StockQuantity; line.IngredientVersion = ingredient.Version; }
            else
            {
                if (ingredient.Version != line.IngredientVersion) throw BusinessException.Conflict("STOCK_CHANGED_REFRESH_REQUIRED");
                Move(ingredient, line.CountedQuantity-line.ExpectedQuantity, "Stocktake", doc.Code, userId);
            }
        }
        doc.Version++;
        if (!refresh) { doc.Status = "Confirmed"; doc.ConfirmedAt = Now; doc.ConfirmedById = userId; }
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return await Stocktake(id, ct);
    }
    public async Task<object> Movements(int? ingredientId, CancellationToken ct, int page = 1)
    {
        page = Math.Max(1,page); var q = db.StockMovements.AsNoTracking().Where(m => ingredientId == null || m.IngredientId == ingredientId);
        var total = await q.CountAsync(ct);
        var items = await (from m in q join i in db.Ingredients on m.IngredientId equals i.Id orderby m.Id descending
            select new { m.Id, m.IngredientId, name = i.Name, i.Unit, m.DeltaQuantity, m.BalanceAfter, m.Type, m.ReferenceCode, m.CreatedAt })
            .Skip((page-1)*30).Take(30).ToListAsync(ct);
        return new { items, page, pageSize = 30, totalCount = total };
    }
}
