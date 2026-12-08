using CoffeeShop.Api.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Api.Data;

public partial class AppDbContext(DbContextOptions<AppDbContext> options) : IdentityDbContext<ApplicationUser>(options)
{
    public DbSet<Category> Categories => Set<Category>();
    public DbSet<Product> Products => Set<Product>();
    public DbSet<CafeTable> CafeTables => Set<CafeTable>();
    public DbSet<Order> Orders => Set<Order>();
    public DbSet<OrderItem> OrderItems => Set<OrderItem>();
    public DbSet<Payment> Payments => Set<Payment>();

    protected override void OnModelCreating(ModelBuilder b)
    {
        base.OnModelCreating(b);
        b.HasCharSet("utf8mb4").UseCollation("utf8mb4_unicode_ci");
        b.Entity<ApplicationUser>(e => {
            e.Property(x => x.Id).HasMaxLength(255);
            e.Property(x => x.FullName).HasMaxLength(100).IsRequired();
            e.Property(x => x.IsActive).HasDefaultValue(true);
            e.Property(x => x.LockoutEnd).HasConversion(v => v.HasValue ? v.Value.UtcDateTime : (DateTime?)null,
                v => v.HasValue ? new DateTimeOffset(DateTime.SpecifyKind(v.Value, DateTimeKind.Utc)) : null).HasColumnType("datetime(6)");
        });
        b.Entity<IdentityRole>().Property(x => x.Id).HasMaxLength(255);
        b.Entity<IdentityUserRole<string>>().Property(x => x.UserId).HasMaxLength(255);
        b.Entity<IdentityUserRole<string>>().Property(x => x.RoleId).HasMaxLength(255);
        b.Entity<IdentityUserClaim<string>>().Property(x => x.UserId).HasMaxLength(255);
        b.Entity<IdentityRoleClaim<string>>().Property(x => x.RoleId).HasMaxLength(255);
        b.Entity<IdentityUserLogin<string>>(e => {
            e.Property(x => x.UserId).HasMaxLength(255);
            e.Property(x => x.LoginProvider).HasMaxLength(128); e.Property(x => x.ProviderKey).HasMaxLength(128);
        });
        b.Entity<IdentityUserToken<string>>(e => {
            e.Property(x => x.UserId).HasMaxLength(255);
            e.Property(x => x.LoginProvider).HasMaxLength(128); e.Property(x => x.Name).HasMaxLength(128);
        });
        b.Entity<Category>(e => {
            e.ToTable("Categories"); e.Property(x => x.Name).HasMaxLength(100).IsRequired();
            e.Property(x => x.IsActive).HasDefaultValue(true);
        });
        b.Entity<Product>(e => {
            e.ToTable("Products"); e.Property(x => x.Name).HasMaxLength(100).IsRequired();
            e.Property(x => x.Description).HasMaxLength(1000); e.Property(x => x.Price).HasPrecision(18, 0);
            e.Property(x => x.IsActive).HasDefaultValue(true); e.Property(x => x.IsAvailable).HasDefaultValue(true);
            e.HasOne<Category>().WithMany().HasForeignKey(x => x.CategoryId).OnDelete(DeleteBehavior.Restrict);
            e.HasIndex(x => x.Name).HasDatabaseName("IX_Products_Name");
        });
        b.Entity<CafeTable>(e => {
            e.ToTable("CafeTables"); e.Property(x => x.Name).HasMaxLength(50).IsRequired();
            e.Property(x => x.Code).HasMaxLength(20).IsRequired(); e.Property(x => x.IsActive).HasDefaultValue(true);
            e.HasIndex(x => x.Code).IsUnique().HasDatabaseName("UX_Tables_Code");
        });
        b.Entity<Order>(e => {
            e.ToTable("Orders"); e.Property(x => x.Code).HasMaxLength(30).IsRequired();
            e.Property(x => x.OrderType).HasMaxLength(10).IsRequired(); e.Property(x => x.Status).HasMaxLength(10).HasDefaultValue("Open");
            e.Property(x => x.CreatedById).HasMaxLength(255); e.Property(x => x.CancelledById).HasMaxLength(255);
            e.Property(x => x.CancelReason).HasMaxLength(500); e.Property(x => x.Version).IsConcurrencyToken().HasDefaultValue(1L);
            e.Property(x => x.OpenTableId).HasComputedColumnSql("CASE WHEN `Status` = 'Open' THEN `TableId` ELSE NULL END", stored: true);
            e.HasIndex(x => x.Code).IsUnique().HasDatabaseName("UX_Orders_Code");
            e.HasIndex(x => x.OpenTableId).IsUnique().HasDatabaseName("UX_Orders_OpenTable");
            e.HasIndex(x => new { x.Status, x.CreatedAt }).HasDatabaseName("IX_Orders_Status_CreatedAt");
            e.HasOne<CafeTable>().WithMany().HasForeignKey(x => x.TableId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.CreatedById).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.CancelledById).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<OrderItem>(e => {
            e.ToTable("OrderItems"); e.Property(x => x.ProductNameSnapshot).HasMaxLength(100).IsRequired();
            e.Property(x => x.UnitPriceSnapshot).HasPrecision(18, 0); e.Property(x => x.Note).HasMaxLength(200);
            e.Property(x => x.PreparationStatus).HasMaxLength(10).HasDefaultValue("Draft");
            e.HasOne<Order>().WithMany().HasForeignKey(x => x.OrderId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<Product>().WithMany().HasForeignKey(x => x.ProductId).OnDelete(DeleteBehavior.Restrict);
            e.HasIndex(x => new { x.PreparationStatus, x.OrderId }).HasDatabaseName("IX_Items_Preparation");
        });
        b.Entity<Payment>(e => {
            e.ToTable("Payments"); e.Property(x => x.Method).HasMaxLength(15).IsRequired(); e.Property(x => x.PaidById).HasMaxLength(255);
            e.Property(x => x.Amount).HasPrecision(18, 0); e.Property(x => x.CashReceived).HasPrecision(18, 0); e.Property(x => x.ChangeAmount).HasPrecision(18, 0);
            e.HasIndex(x => x.OrderId).IsUnique().HasDatabaseName("UX_Payments_Order");
            e.HasIndex(x => x.PaidAt).HasDatabaseName("IX_Payments_PaidAt");
            e.HasIndex(x => new { x.PaidById, x.PaidAt }).HasDatabaseName("IX_Payments_Staff_Date");
            e.HasOne<Order>().WithMany().HasForeignKey(x => x.OrderId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x => x.PaidById).OnDelete(DeleteBehavior.Restrict);
        });
        ConfigureOperations(b);
        ConfigureOrderChanges(b);
        ConfigureKitchen(b);
        foreach (var entity in b.Model.GetEntityTypes())
        foreach (var property in entity.GetProperties())
            if (property.ClrType == typeof(DateTime) || property.ClrType == typeof(DateTime?)) property.SetColumnType("datetime(6)");
    }
}
