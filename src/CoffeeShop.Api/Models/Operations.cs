namespace CoffeeShop.Api.Models;

public class Area
{
    public int Id { get; set; }
    public string Name { get; set; } = "";
    public bool IsActive { get; set; } = true;
}
public class CashShift
{
    public int Id { get; set; }
    public string Code { get; set; } = "";
    public string UserId { get; set; } = "";
    public string Status { get; set; } = "Open";
    public DateTime OpenedAt { get; set; }
    public decimal OpeningCash { get; set; }
    public DateTime? ClosedAt { get; set; }
    public decimal? ExpectedCash { get; set; }
    public decimal? CountedCash { get; set; }
    public decimal? Difference { get; set; }
    public long Version { get; set; } = 1;
    public string? OpenUserId { get; private set; }
}
public class CashMovement
{
    public int Id { get; set; }
    public int ShiftId { get; set; }
    public string Type { get; set; } = "";
    public decimal Amount { get; set; }
    public string Reason { get; set; } = "";
    public DateTime CreatedAt { get; set; }
    public string CreatedById { get; set; } = "";
}
public class Ingredient
{
    public bool IsTracked { get; set; } = true;
    public int Id { get; set; }
    public string Name { get; set; } = "";
    public string Unit { get; set; } = "";
    public decimal StockQuantity { get; set; }
    public decimal ReorderLevel { get; set; }
    public bool IsActive { get; set; } = true;
    public long Version { get; set; } = 1;
}
public class RecipeLine
{
    public int Id { get; set; }
    public int ProductId { get; set; }
    public int IngredientId { get; set; }
    public decimal Quantity { get; set; }
}
public class GoodsReceipt
{
    public int Id { get; set; }
    public string Code { get; set; } = "";
    public string Status { get; set; } = "Draft";
    public string? Note { get; set; }
    public DateTime CreatedAt { get; set; }
    public string CreatedById { get; set; } = "";
    public DateTime? ConfirmedAt { get; set; }
    public string? ConfirmedById { get; set; }
    public long Version { get; set; } = 1;
}
public class GoodsReceiptItem
{
    public int Id { get; set; }
    public int GoodsReceiptId { get; set; }
    public int IngredientId { get; set; }
    public decimal Quantity { get; set; }
    public decimal UnitCost { get; set; }
}
public class Stocktake
{
    public int Id { get; set; }
    public string Code { get; set; } = "";
    public string Status { get; set; } = "Draft";
    public string? Note { get; set; }
    public DateTime CreatedAt { get; set; }
    public string CreatedById { get; set; } = "";
    public DateTime? ConfirmedAt { get; set; }
    public string? ConfirmedById { get; set; }
    public long Version { get; set; } = 1;
}
public class StocktakeItem
{
    public int Id { get; set; }
    public int StocktakeId { get; set; }
    public int IngredientId { get; set; }
    public decimal ExpectedQuantity { get; set; }
    public decimal CountedQuantity { get; set; }
    public long IngredientVersion { get; set; }
}
public class StockMovement
{
    public int Id { get; set; }
    public int IngredientId { get; set; }
    public decimal DeltaQuantity { get; set; }
    public decimal BalanceAfter { get; set; }
    public string Type { get; set; } = "";
    public string ReferenceCode { get; set; } = "";
    public DateTime CreatedAt { get; set; }
    public string CreatedById { get; set; } = "";
}
public class ShopSetting
{
    public int Id { get; set; }
    public string BankName { get; set; } = "";
    public string AccountNumber { get; set; } = "";
    public string AccountName { get; set; } = "";
    public string? QrImagePath { get; set; }
}
