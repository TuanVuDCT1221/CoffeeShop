using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Api.Data;

public partial class AppDbContext
{
    public DbSet<Area> Areas => Set<Area>();
    public DbSet<CashShift> CashShifts => Set<CashShift>();
    public DbSet<CashMovement> CashMovements => Set<CashMovement>();
    public DbSet<Ingredient> Ingredients => Set<Ingredient>();
    public DbSet<RecipeLine> RecipeLines => Set<RecipeLine>();
    public DbSet<GoodsReceipt> GoodsReceipts => Set<GoodsReceipt>();
    public DbSet<GoodsReceiptItem> GoodsReceiptItems => Set<GoodsReceiptItem>();
    public DbSet<Stocktake> Stocktakes => Set<Stocktake>();
    public DbSet<StocktakeItem> StocktakeItems => Set<StocktakeItem>();
    public DbSet<StockMovement> StockMovements => Set<StockMovement>();
    public DbSet<ShopSetting> ShopSettings => Set<ShopSetting>();
    private static void ConfigureOperations(ModelBuilder b)
    {
        b.Entity<Area>(e => { e.ToTable("Areas"); e.Property(x => x.Name).HasMaxLength(100); });
        b.Entity<CafeTable>().HasOne<Area>().WithMany().HasForeignKey(x => x.AreaId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<OrderItem>(e => {
            e.Property(x => x.PreparedById).HasMaxLength(255); e.Property(x => x.DeliveredById).HasMaxLength(255);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.PreparedById).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.DeliveredById).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<CashShift>(e => {
            e.ToTable("CashShifts"); e.Property(x => x.Code).HasMaxLength(30); e.HasIndex(x => x.Code).IsUnique();
            e.Property(x => x.UserId).HasMaxLength(255); e.Property(x => x.Status).HasMaxLength(10);
            e.Property(x => x.Version).IsConcurrencyToken();
            e.Property(x => x.OpenUserId).HasMaxLength(255).HasComputedColumnSql("CASE WHEN `Status`='Open' THEN `UserId` ELSE NULL END", stored: true);
            e.HasIndex(x => x.OpenUserId).IsUnique();
            e.Property(x => x.OpeningCash).HasPrecision(18,0); e.Property(x => x.ExpectedCash).HasPrecision(18,0);
            e.Property(x => x.CountedCash).HasPrecision(18,0); e.Property(x => x.Difference).HasPrecision(18,0);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<Payment>().HasOne<CashShift>().WithMany().HasForeignKey(x => x.ShiftId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<CashMovement>(e => {
            e.ToTable("CashMovements"); e.Property(x => x.Type).HasMaxLength(5); e.Property(x => x.Amount).HasPrecision(18,0);
            e.Property(x => x.Reason).HasMaxLength(500); e.Property(x => x.CreatedById).HasMaxLength(255);
            e.HasOne<CashShift>().WithMany().HasForeignKey(x => x.ShiftId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.CreatedById).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<Ingredient>(e => {
            e.ToTable("Ingredients"); e.Property(x => x.Name).HasMaxLength(100); e.Property(x => x.Unit).HasMaxLength(20);
            e.Property(x => x.StockQuantity).HasPrecision(18,3); e.Property(x => x.ReorderLevel).HasPrecision(18,3);
            e.Property(x => x.Version).IsConcurrencyToken();
        });
        b.Entity<RecipeLine>(e => {
            e.ToTable("RecipeLines"); e.Property(x => x.Quantity).HasPrecision(18,3); e.HasIndex(x => new { x.ProductId, x.IngredientId }).IsUnique();
            e.HasOne<Product>().WithMany().HasForeignKey(x => x.ProductId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<Ingredient>().WithMany().HasForeignKey(x => x.IngredientId).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<GoodsReceipt>(e => {
            e.ToTable("GoodsReceipts"); e.Property(x => x.Code).HasMaxLength(30); e.HasIndex(x => x.Code).IsUnique();
            e.Property(x => x.Status).HasMaxLength(10); e.Property(x => x.Note).HasMaxLength(500); e.Property(x => x.Version).IsConcurrencyToken();
            e.Property(x => x.CreatedById).HasMaxLength(255); e.Property(x => x.ConfirmedById).HasMaxLength(255);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.CreatedById).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.ConfirmedById).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<GoodsReceiptItem>(e => {
            e.ToTable("GoodsReceiptItems"); e.Property(x => x.Quantity).HasPrecision(18,3); e.Property(x => x.UnitCost).HasPrecision(18,0);
            e.HasIndex(x => new { x.GoodsReceiptId, x.IngredientId }).IsUnique();
            e.HasOne<GoodsReceipt>().WithMany().HasForeignKey(x => x.GoodsReceiptId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<Ingredient>().WithMany().HasForeignKey(x => x.IngredientId).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<Stocktake>(e => {
            e.ToTable("Stocktakes"); e.Property(x => x.Code).HasMaxLength(30); e.HasIndex(x => x.Code).IsUnique();
            e.Property(x => x.Status).HasMaxLength(10); e.Property(x => x.Note).HasMaxLength(500); e.Property(x => x.Version).IsConcurrencyToken();
            e.Property(x => x.CreatedById).HasMaxLength(255); e.Property(x => x.ConfirmedById).HasMaxLength(255);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.CreatedById).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.ConfirmedById).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<StocktakeItem>(e => {
            e.ToTable("StocktakeItems"); e.Property(x => x.ExpectedQuantity).HasPrecision(18,3); e.Property(x => x.CountedQuantity).HasPrecision(18,3);
            e.HasIndex(x => new { x.StocktakeId, x.IngredientId }).IsUnique();
            e.HasOne<Stocktake>().WithMany().HasForeignKey(x => x.StocktakeId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<Ingredient>().WithMany().HasForeignKey(x => x.IngredientId).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<StockMovement>(e => {
            e.ToTable("StockMovements"); e.Property(x => x.DeltaQuantity).HasPrecision(18,3); e.Property(x => x.BalanceAfter).HasPrecision(18,3);
            e.Property(x => x.Type).HasMaxLength(20); e.Property(x => x.ReferenceCode).HasMaxLength(30); e.Property(x => x.CreatedById).HasMaxLength(255);
            e.HasOne<Ingredient>().WithMany().HasForeignKey(x => x.IngredientId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.CreatedById).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<ShopSetting>(e => {
            e.ToTable("ShopSettings"); e.Property(x => x.Id).ValueGeneratedNever();
            e.Property(x => x.BankName).HasMaxLength(100); e.Property(x => x.AccountName).HasMaxLength(100);
            e.Property(x => x.AccountNumber).HasMaxLength(50); e.Property(x => x.QrImagePath).HasMaxLength(255);
        });
    }
}
