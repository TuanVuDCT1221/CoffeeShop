namespace CoffeeShop.Domain;

public sealed class MenuCategory
{
    public long Id { get; set; }
    public long StoreId { get; set; }
    public string Name { get; set; } = "";
    public int SortOrder { get; set; }
    public bool IsActive { get; set; }
}
