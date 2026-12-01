namespace CoffeeShop.Application;

public sealed record CategoryDto(long Id, string Name);
public interface IMenuQueries
{
    Task<IReadOnlyList<CategoryDto>> GetCategoriesAsync(CancellationToken cancellationToken);
}
