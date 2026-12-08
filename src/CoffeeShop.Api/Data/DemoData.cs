using System.Text.Json;
using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Api.Data;

public static class DemoData
{
    public const string Marker = "CompleteMenuDemoV1";
    private sealed record Menu(List<IngredientSeed> Ingredients, List<ProductSeed> Products);
    private sealed record IngredientSeed(string Name, string Unit, decimal Quantity, decimal ReorderLevel, decimal UnitCost);
    private sealed record ProductSeed(string Name, string Category, decimal Price, Dictionary<string, decimal> Recipe, bool RequiresPreparation = true);

    public static async Task Apply(AppDbContext db, string userId)
    {
        // One atomic, repeat-safe import. Never overwrite existing prices, recipes or tables.
        await using var tx = await db.Database.BeginTransactionAsync();
        var applied = await db.Database.SqlQueryRaw<int>("SELECT COUNT(*) AS Value FROM SchemaUpdates WHERE Name='CompleteMenuDemoV1'").SingleAsync();
        if (applied > 0) { Console.WriteLine("Dữ liệu mẫu đã có; không nhập tồn thêm lần nữa."); return; }
        var assembly = typeof(DemoData).Assembly;
        await using var stream = assembly.GetManifestResourceStream(assembly.GetManifestResourceNames().Single(n => n.EndsWith("demo-menu.json")))!;
        var menu = (await JsonSerializer.DeserializeAsync<Menu>(stream, new JsonSerializerOptions { PropertyNameCaseInsensitive = true }))!;
        foreach (var name in new[] { "Tầng trệt", "Tầng 1", "Sân vườn", "Ban công" })
            if (!await db.Areas.AnyAsync(a => a.Name == name)) db.Areas.Add(new Area { Name = name });
        await db.SaveChangesAsync();
        foreach (var (areaName, prefix, count) in new[] { ("Tầng trệt", "B", 10), ("Tầng 1", "T1-", 8), ("Sân vườn", "SV-", 6), ("Ban công", "BC-", 4) })
        {
            var area = await db.Areas.FirstAsync(a => a.Name == areaName);
            for (var i = 1; i <= count; i++)
            {
                var code = prefix + i.ToString("00");
                if (!await db.CafeTables.AnyAsync(t => t.Code == code))
                    db.CafeTables.Add(new CafeTable { Code = code, Name = prefix == "B" ? $"Bàn {i}" : $"{areaName} · Bàn {i}", AreaId = area.Id });
            }
        }
        foreach (var name in menu.Products.Select(p => p.Category).Distinct())
            if (!await db.Categories.AnyAsync(c => c.Name == name)) db.Categories.Add(new Category { Name = name });
        await db.SaveChangesAsync();
        foreach (var p in menu.Products)
            if (!await db.Products.AnyAsync(x => x.Name == p.Name))
                db.Products.Add(new Product { Name = p.Name, Price = p.Price, CategoryId = (await db.Categories.FirstAsync(c => c.Name == p.Category)).Id,
                    RequiresPreparation = p.RequiresPreparation });
        foreach (var i in menu.Ingredients)
        {
            var existing = await db.Ingredients.FirstOrDefaultAsync(x => x.Name == i.Name);
            if (existing is not null && existing.Unit != i.Unit) throw new InvalidOperationException($"Đơn vị {i.Name} khác dữ liệu mẫu; cần kiểm tra trước khi nhập.");
            if (existing is null) db.Ingredients.Add(new Ingredient { Name = i.Name, Unit = i.Unit, ReorderLevel = i.ReorderLevel });
        }
        await db.SaveChangesAsync();
        var ingredients = await db.Ingredients.ToDictionaryAsync(i => i.Name);
        var products = await db.Products.ToListAsync();
        foreach (var product in products)
        {
            if (await db.RecipeLines.AnyAsync(r => r.ProductId == product.Id)) continue;
            var seed = menu.Products.SingleOrDefault(p => p.Name == product.Name)
                ?? throw new InvalidOperationException($"Món {product.Name} chưa có công thức mẫu; cần khai báo trước khi seed.");
            db.RecipeLines.AddRange(seed.Recipe.Select(r => new RecipeLine { ProductId = product.Id, IngredientId = ingredients[r.Key].Id, Quantity = r.Value }));
        }
        var now = DateTime.UtcNow;
        var receipt = new GoodsReceipt { Code = "NK-MAU-20261208", Note = "Nhập tồn ban đầu phục vụ đồ án; dữ liệu mẫu, không phải hóa đơn mua hàng thực tế.",
            CreatedAt = now, CreatedById = userId, ConfirmedAt = now, ConfirmedById = userId, Status = "Confirmed", Version = 2 };
        db.GoodsReceipts.Add(receipt); await db.SaveChangesAsync();
        foreach (var seed in menu.Ingredients)
        {
            var ingredient = ingredients[seed.Name];
            if (!ingredient.IsActive) throw new InvalidOperationException($"Nguyên liệu {ingredient.Name} đã ngừng sử dụng.");
            ingredient.StockQuantity += seed.Quantity; ingredient.Version++;
            db.GoodsReceiptItems.Add(new GoodsReceiptItem { GoodsReceiptId = receipt.Id, IngredientId = ingredient.Id, Quantity = seed.Quantity, UnitCost = seed.UnitCost });
            db.StockMovements.Add(new StockMovement { IngredientId = ingredient.Id, DeltaQuantity = seed.Quantity, BalanceAfter = ingredient.StockQuantity,
                Type = "Receipt", ReferenceCode = receipt.Code, CreatedById = userId, CreatedAt = now });
        }
        await db.SaveChangesAsync();
        await db.Database.ExecuteSqlInterpolatedAsync($"INSERT INTO SchemaUpdates(Name,AppliedAt) VALUES({Marker},{now})");
        await tx.CommitAsync();
        Console.WriteLine($"Đã nhập dữ liệu mẫu: {products.Count} món có công thức, {menu.Ingredients.Count} nguyên liệu; phiếu {receipt.Code}.");
    }
}
