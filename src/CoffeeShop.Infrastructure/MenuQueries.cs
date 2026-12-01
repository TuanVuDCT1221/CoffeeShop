using CoffeeShop.Application;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Infrastructure;

public sealed class MenuQueries(CoffeeShopDbContext db, long storeId) : IMenuQueries
{
    public async Task<IReadOnlyList<CategoryDto>> GetCategoriesAsync(CancellationToken cancellationToken) =>
        await db.Categories.AsNoTracking().Where(x => x.StoreId == storeId && x.IsActive)
            .OrderBy(x => x.SortOrder).ThenBy(x => x.Id)
            .Select(x => new CategoryDto(x.Id, x.Name)).ToListAsync(cancellationToken);
}
