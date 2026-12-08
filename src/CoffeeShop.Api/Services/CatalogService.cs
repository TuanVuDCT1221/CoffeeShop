using System.Data;
using CoffeeShop.Api.Data;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Api.Services;

public class CatalogService(AppDbContext db)
{
    public async Task<List<Category>> Categories(CancellationToken ct) => await db.Categories.AsNoTracking().OrderBy(x => x.Id).ToListAsync(ct);
    public async Task<Category> SaveCategory(int? id, CategoryRequest request, CancellationToken ct)
    {
        var row = id is int key ? await db.Categories.FindAsync([key], ct) ?? throw BusinessException.Missing() : new Category();
        row.Name = BusinessRules.Text(request.Name);
        if (id is null) db.Categories.Add(row);
        await db.SaveChangesAsync(ct); return row;
    }
    public async Task<Category> CategoryActive(int id, bool active, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var rows = await db.Categories.FromSqlInterpolated($"SELECT * FROM Categories WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        var row = rows.SingleOrDefault() ?? throw BusinessException.Missing();
        if (!active && await db.Products.AnyAsync(x => x.CategoryId == id && x.IsActive, ct))
            throw BusinessException.Bad("CATEGORY_IN_USE", "Hãy ngừng các món trong danh mục trước.");
        row.IsActive = active; await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return row;
    }
    public async Task<PageResult<Product>> Products(string? search, int? categoryId, int page, int pageSize, CancellationToken ct)
    {
        page = Math.Max(1, page); pageSize = Math.Clamp(pageSize, 1, 100);
        var q = db.Products.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(search)) q = q.Where(x => x.Name.Contains(search));
        if (categoryId is int id) q = q.Where(x => x.CategoryId == id);
        var count = await q.CountAsync(ct);
        var products = await q.OrderBy(x => x.Id).Skip((page - 1) * pageSize).Take(pageSize).ToListAsync(ct);
        var ids = products.Select(p => p.Id).ToList();
        var lines = await (from r in db.RecipeLines.AsNoTracking() join i in db.Ingredients on r.IngredientId equals i.Id
            where ids.Contains(r.ProductId) select new { r.ProductId, r.Quantity, i.Name, i.Unit, i.StockQuantity, i.IsActive }).ToListAsync(ct);
        var activeCategories = await db.Categories.Where(c => c.IsActive).Select(c => c.Id).ToListAsync(ct);
        foreach (var product in products)
        {
            var recipe = lines.Where(r => r.ProductId == product.Id).ToList();
            product.HasRecipe = recipe.Count > 0;
            product.MaxServings = recipe.Count == 0 || recipe.Any(r => !r.IsActive || r.Quantity <= 0) ? 0
                : (int)Math.Min(int.MaxValue, recipe.Min(r => decimal.Floor(r.StockQuantity / r.Quantity)));
            product.StockIssue = !product.HasRecipe ? "Chưa có công thức" : recipe.Any(r => !r.IsActive) ? "Nguyên liệu đã ngừng sử dụng"
                : product.MaxServings == 0 ? "Không đủ nguyên liệu: " + string.Join(", ", recipe.Where(r => r.StockQuantity < r.Quantity).Select(r => r.Name)) : null;
            product.CanSell = product.IsActive && product.IsAvailable && activeCategories.Contains(product.CategoryId) && product.MaxServings > 0;
        }
        return new(products, page, pageSize, count);
    }
    private async Task CheckCategory(int id, CancellationToken ct)
    {
        var rows = await db.Categories.FromSqlInterpolated($"SELECT * FROM Categories WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        if (rows.SingleOrDefault() is not { IsActive: true }) throw BusinessException.Bad("CATEGORY_INACTIVE", "Danh mục không tồn tại hoặc đã ngừng.");
    }
    public async Task<Product> SaveProduct(int? id, ProductRequest request, CancellationToken ct)
    {
        BusinessRules.Money(request.Price);
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        await CheckCategory(request.CategoryId, ct);
        Product row;
        if (id is int key)
        {
            var rows = await db.Products.FromSqlInterpolated($"SELECT * FROM Products WHERE Id={key} FOR UPDATE").ToListAsync(ct);
            row = rows.SingleOrDefault() ?? throw BusinessException.Missing();
        }
        else { row = new(); db.Products.Add(row); }
        row.CategoryId = request.CategoryId; row.Name = BusinessRules.Text(request.Name);
        row.Price = request.Price; row.Description = request.Description?.Trim(); row.RequiresPreparation = request.RequiresPreparation;
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return row;
    }
    public async Task<Product> ProductActive(int id, bool active, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var row = await db.Products.SingleOrDefaultAsync(x => x.Id == id, ct) ?? throw BusinessException.Missing();
        await CheckCategory(row.CategoryId, ct);
        // Reload with lock, avoiding lost edits to availability or price.
        await db.Entry(row).ReloadAsync(ct);
        var rows = await db.Products.FromSqlInterpolated($"SELECT * FROM Products WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        row = rows.Single(); row.IsActive = active;
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return row;
    }
    public async Task<Product> Availability(int id, bool available, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var rows = await db.Products.FromSqlInterpolated($"SELECT * FROM Products WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        var row = rows.SingleOrDefault() ?? throw BusinessException.Missing();
        row.IsAvailable = available;
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return row;
    }
    public async Task<object> Tables(CancellationToken ct) => await db.CafeTables.AsNoTracking().OrderBy(x => x.Code)
        .Select(x => new { x.Id, x.Code, x.Name, x.IsActive, x.AreaId,
            areaName = db.Areas.Where(a => a.Id==x.AreaId).Select(a => a.Name).FirstOrDefault(),
            openOrderId = db.Orders.Where(o => o.OpenTableId == x.Id).Select(o => (int?)o.Id).FirstOrDefault(),
            status = db.Orders.Any(o => o.OpenTableId == x.Id && o.ProformaPrintedAt!=null) ? "Proforma" : db.Orders.Any(o => o.OpenTableId == x.Id) ? "Occupied" : "Empty" }).ToListAsync(ct);
    public async Task<CafeTable> SaveTable(int? id, TableRequest request, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var areaId = request.AreaId ?? await db.Areas.Where(a=>a.IsActive).OrderBy(a=>a.Id).Select(a=>(int?)a.Id).FirstOrDefaultAsync(ct);
        var areas = await db.Areas.FromSqlInterpolated($"SELECT * FROM Areas WHERE Id={areaId} FOR UPDATE").ToListAsync(ct);
        if (areas.SingleOrDefault() is not { IsActive:true }) throw BusinessException.Bad("AREA_INACTIVE","Chọn khu vực đang hoạt động.");
        CafeTable row;
        if (id is int key)
        {
            var rows = await db.CafeTables.FromSqlInterpolated($"SELECT * FROM CafeTables WHERE Id={key} FOR UPDATE").ToListAsync(ct);
            row = rows.SingleOrDefault() ?? throw BusinessException.Missing();
        }
        else { row = new(); db.CafeTables.Add(row); }
        row.Code = BusinessRules.Text(request.Code).ToUpperInvariant(); row.Name = BusinessRules.Text(request.Name); row.AreaId=areaId;
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return row;
    }
    public async Task<CafeTable> TableActive(int id, bool active, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var rows = await db.CafeTables.FromSqlInterpolated($"SELECT * FROM CafeTables WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        var row = rows.SingleOrDefault() ?? throw BusinessException.Missing();
        if (!active && await db.Orders.AnyAsync(x => x.OpenTableId == id, ct))
            throw BusinessException.Bad("TABLE_OCCUPIED", "Không thể ngừng bàn đang có khách.");
        row.IsActive = active; await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return row;
    }
}
