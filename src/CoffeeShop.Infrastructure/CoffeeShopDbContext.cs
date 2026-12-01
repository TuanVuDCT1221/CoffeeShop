using CoffeeShop.Domain;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Infrastructure;

// Database-first: SQL scripts are the source of truth; never EnsureCreated/Migrate
// this partial read model over the complete 59-table schema.
public sealed class CoffeeShopDbContext(DbContextOptions<CoffeeShopDbContext> options) : DbContext(options)
{
    public DbSet<MenuCategory> Categories => Set<MenuCategory>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        var category = modelBuilder.Entity<MenuCategory>();
        category.ToTable("categories");
        category.HasKey(x => x.Id);
        category.Property(x => x.Id).HasColumnName("id");
        category.Property(x => x.StoreId).HasColumnName("store_id");
        category.Property(x => x.Name).HasColumnName("name").HasMaxLength(100);
        category.Property(x => x.SortOrder).HasColumnName("sort_order");
        category.Property(x => x.IsActive).HasColumnName("is_active");
    }
}
