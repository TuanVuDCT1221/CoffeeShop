using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Api.Data;
public partial class AppDbContext
{
    public DbSet<OrderItemStock> OrderItemStocks => Set<OrderItemStock>();
    public DbSet<OrderOperation> OrderOperations => Set<OrderOperation>();
    private static void ConfigureOrderChanges(ModelBuilder b)
    {
        b.Entity<Order>().HasOne<Order>().WithMany().HasForeignKey(o => o.MergedIntoOrderId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<OrderItem>(e => {
            e.Property(i => i.CancelReason).HasMaxLength(500); e.Property(i => i.CancelledFromStatus).HasMaxLength(10);
            e.Property(i => i.CancelledById).HasMaxLength(255);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(i => i.CancelledById).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<OrderItemStock>(e => {
            e.ToTable("OrderItemStocks"); e.Property(s => s.Quantity).HasPrecision(18,3);
            e.HasIndex(s => new { s.OrderItemId, s.IngredientId }).IsUnique();
            e.HasOne<OrderItem>().WithMany().HasForeignKey(s => s.OrderItemId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<Ingredient>().WithMany().HasForeignKey(s => s.IngredientId).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<OrderOperation>(e => {
            e.Property(o => o.SourceTableName).HasMaxLength(50); e.Property(o => o.TargetTableName).HasMaxLength(50);
            e.ToTable("OrderOperations"); e.Property(o => o.Type).HasMaxLength(10); e.Property(o => o.DetailsJson).HasColumnType("text");
            e.Property(o => o.CreatedById).HasMaxLength(255);
            e.HasOne<Order>().WithMany().HasForeignKey(o => o.SourceOrderId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<Order>().WithMany().HasForeignKey(o => o.TargetOrderId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(o => o.CreatedById).OnDelete(DeleteBehavior.Restrict);
        });
    }
}
