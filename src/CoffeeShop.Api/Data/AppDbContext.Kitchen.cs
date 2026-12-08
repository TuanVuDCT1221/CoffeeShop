using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;
namespace CoffeeShop.Api.Data;
public partial class AppDbContext
{
    public DbSet<CancellationRequest> CancellationRequests => Set<CancellationRequest>();
    public DbSet<CancellationRequestItem> CancellationRequestItems => Set<CancellationRequestItem>();
    public DbSet<OrderNotification> OrderNotifications => Set<OrderNotification>();
    public DbSet<NotificationRead> NotificationReads => Set<NotificationRead>();
    private static void ConfigureKitchen(ModelBuilder b)
    {
        b.Entity<Product>().Property(p=>p.ImagePath).HasMaxLength(255);
        b.Entity<CancellationRequest>(e=>{
            e.ToTable("CancellationRequests");e.Property(x=>x.Code).HasMaxLength(30);e.HasIndex(x=>x.Code).IsUnique();
            e.Property(x=>x.OrderCode).HasMaxLength(30);e.Property(x=>x.TableName).HasMaxLength(50);e.Property(x=>x.Type).HasMaxLength(10);e.Property(x=>x.Status).HasMaxLength(10);
            e.Property(x=>x.Reason).HasMaxLength(500);e.Property(x=>x.ReviewReason).HasMaxLength(500);e.Property(x=>x.Version).IsConcurrencyToken();
            e.Property(x=>x.RequestedById).HasMaxLength(255);e.Property(x=>x.ReviewedById).HasMaxLength(255);
            e.Property(x=>x.RequestedByName).HasMaxLength(100);e.Property(x=>x.ReviewedByName).HasMaxLength(100);
            e.HasOne<Order>().WithMany().HasForeignKey(x=>x.OrderId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x=>x.RequestedById).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x=>x.ReviewedById).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<CancellationRequestItem>(e=>{
            e.ToTable("CancellationRequestItems");e.Property(x=>x.ProductName).HasMaxLength(100);e.Property(x=>x.PreparationStatus).HasMaxLength(10);e.Property(x=>x.UnitPrice).HasPrecision(18,0);
            e.Property(x=>x.PendingItemId).HasComputedColumnSql("CASE WHEN IsPending=1 THEN OrderItemId ELSE NULL END",stored:true);e.HasIndex(x=>x.PendingItemId).IsUnique();
            e.HasOne<CancellationRequest>().WithMany().HasForeignKey(x=>x.CancellationRequestId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<OrderItem>().WithMany().HasForeignKey(x=>x.OrderItemId).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<OrderNotification>(e=>{
            e.ToTable("OrderNotifications");e.Property(x=>x.Audience).HasMaxLength(20);e.Property(x=>x.RecipientUserId).HasMaxLength(255);e.Property(x=>x.Title).HasMaxLength(150);e.Property(x=>x.Body).HasMaxLength(1200);
            e.HasOne<CancellationRequest>().WithMany().HasForeignKey(x=>x.CancellationRequestId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<Order>().WithMany().HasForeignKey(x=>x.OrderId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x=>x.RecipientUserId).OnDelete(DeleteBehavior.Restrict);
        });
        b.Entity<NotificationRead>(e=>{
            e.ToTable("NotificationReads");e.HasKey(x=>new{x.NotificationId,x.UserId});e.Property(x=>x.UserId).HasMaxLength(255);
            e.HasOne<OrderNotification>().WithMany().HasForeignKey(x=>x.NotificationId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<ApplicationUser>().WithMany().HasForeignKey(x=>x.UserId).OnDelete(DeleteBehavior.Restrict);
        });
    }
}
