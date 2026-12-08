namespace CoffeeShop.Api.Models;

public class OrderItemStock
{
    public int Id { get; set; }
    public int OrderItemId { get; set; }
    public int IngredientId { get; set; }
    public decimal Quantity { get; set; }
}
public class OrderOperation
{
    public string SourceTableName { get; set; } = "";
    public string TargetTableName { get; set; } = "";
    public int Id { get; set; }
    public int SourceOrderId { get; set; }
    public int TargetOrderId { get; set; }
    public string Type { get; set; } = "";
    public string DetailsJson { get; set; } = "";
    public DateTime CreatedAt { get; set; }
    public string CreatedById { get; set; } = "";
}
