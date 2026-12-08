using Microsoft.AspNetCore.Identity;

namespace CoffeeShop.Api.Models;

public class ApplicationUser : IdentityUser
{
    public string FullName { get; set; } = "";
    public bool IsActive { get; set; } = true;
}
public class Category
{
    public int Id { get; set; }
    public string Name { get; set; } = "";
    public bool IsActive { get; set; } = true;
}
public class Product
{
    public string? ImagePath { get; set; }
    [System.ComponentModel.DataAnnotations.Schema.NotMapped] public bool HasRecipe { get; set; }
    [System.ComponentModel.DataAnnotations.Schema.NotMapped] public bool CanSell { get; set; }
    [System.ComponentModel.DataAnnotations.Schema.NotMapped] public int MaxServings { get; set; }
    [System.ComponentModel.DataAnnotations.Schema.NotMapped] public string? StockIssue { get; set; }
    public bool RequiresPreparation { get; set; } = true;
    public int Id { get; set; }
    public int CategoryId { get; set; }
    public string Name { get; set; } = "";
    public decimal Price { get; set; }
    public string? Description { get; set; }
    public bool IsAvailable { get; set; } = true;
    public bool IsActive { get; set; } = true;
}
public class CafeTable
{
    public int? AreaId { get; set; }
    public int Id { get; set; }
    public string Code { get; set; } = "";
    public string Name { get; set; } = "";
    public bool IsActive { get; set; } = true;
}
public class Order
{
    public int? MergedIntoOrderId { get; set; }
    public DateTime? ProformaPrintedAt { get; set; }
    public int Id { get; set; }
    public string Code { get; set; } = "";
    public string OrderType { get; set; } = "";
    public int? TableId { get; set; }
    public string Status { get; set; } = "Open";
    public string CreatedById { get; set; } = "";
    public DateTime CreatedAt { get; set; }
    public DateTime? CancelledAt { get; set; }
    public string? CancelledById { get; set; }
    public string? CancelReason { get; set; }
    public long Version { get; set; } = 1;
    public int? OpenTableId { get; private set; }
}
public class OrderItem
{
    public DateTime? CancelledAt { get; set; }
    public string? CancelledById { get; set; }
    public string? CancelReason { get; set; }
    public string? CancelledFromStatus { get; set; }
    public bool StockReturned { get; set; }
    public int Id { get; set; }
    public int OrderId { get; set; }
    public int ProductId { get; set; }
    public string ProductNameSnapshot { get; set; } = "";
    public decimal UnitPriceSnapshot { get; set; }
    public int Quantity { get; set; }
    public string? Note { get; set; }
    public string PreparationStatus { get; set; } = "Draft";
    public bool StockDeducted { get; set; }
    public DateTime? SentAt { get; set; }
    public DateTime? StartedAt { get; set; }
    public DateTime? CompletedAt { get; set; }
    public DateTime? DeliveredAt { get; set; }
    public string? PreparedById { get; set; }
    public string? DeliveredById { get; set; }
    public DateTime CreatedAt { get; set; }
}
public class Payment
{
    public int? ShiftId { get; set; }
    public int Id { get; set; }
    public int OrderId { get; set; }
    public decimal Amount { get; set; }
    public string Method { get; set; } = "";
    public decimal? CashReceived { get; set; }
    public decimal? ChangeAmount { get; set; }
    public string PaidById { get; set; } = "";
    public DateTime PaidAt { get; set; }
}
