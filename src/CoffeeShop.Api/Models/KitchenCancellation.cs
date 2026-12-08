namespace CoffeeShop.Api.Models;
public class CancellationRequest
{
    public int Id { get; set; }
    public string Code { get; set; } = "";
    public int OrderId { get; set; }
    public string OrderCode { get; set; } = "";
    public string TableName { get; set; } = "";
    public string Type { get; set; } = "Items";
    public string Status { get; set; } = "Pending";
    public string Reason { get; set; } = "";
    public string RequestedById { get; set; } = "";
    public string RequestedByName { get; set; } = "";
    public DateTime CreatedAt { get; set; }
    public string? ReviewedById { get; set; }
    public string? ReviewedByName { get; set; }
    public DateTime? ReviewedAt { get; set; }
    public string? ReviewReason { get; set; }
    public long Version { get; set; } = 1;
}
public class CancellationRequestItem
{
    public int Id { get; set; }
    public int CancellationRequestId { get; set; }
    public int OrderItemId { get; set; }
    public string ProductName { get; set; } = "";
    public int Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public string PreparationStatus { get; set; } = "";
    public bool IsPending { get; set; } = true;
    public bool StockReturned { get; set; }
    public int? PendingItemId { get; private set; }
}
public class OrderNotification
{
    public int Id { get; set; }
    public int CancellationRequestId { get; set; }
    public int OrderId { get; set; }
    public string Audience { get; set; } = "";
    public string? RecipientUserId { get; set; }
    public string Title { get; set; } = "";
    public string Body { get; set; } = "";
    public DateTime CreatedAt { get; set; }
}
public class NotificationRead
{
    public int NotificationId { get; set; }
    public string UserId { get; set; } = "";
    public DateTime ReadAt { get; set; }
}
