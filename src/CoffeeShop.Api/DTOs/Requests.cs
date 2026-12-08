using System.ComponentModel.DataAnnotations;

namespace CoffeeShop.Api.DTOs;

public record LoginRequest([Required, StringLength(256)] string UserName, [Required] string Password);
public record ChangePasswordRequest([Required] string CurrentPassword, [Required, MinLength(8)] string NewPassword);
public record CreateStaffRequest([Required, StringLength(100)] string UserName, [Required, StringLength(100)] string FullName,
    [Required, MinLength(8)] string Password, string Role = "Staff");
public record StaffUpdateRequest([Required, StringLength(100)] string FullName, string? Role = null);
public record PasswordRequest([Required, MinLength(8)] string NewPassword);
public record ActiveRequest(bool IsActive);
public record AvailabilityRequest(bool IsAvailable);
public record CategoryRequest([Required, StringLength(100)] string Name);
public record ProductRequest([Range(1, int.MaxValue)] int CategoryId, [Required, StringLength(100)] string Name,
    [Range(typeof(decimal), "1", "999999999999999999")] decimal Price, [StringLength(1000)] string? Description, bool RequiresPreparation = true);
public record TableRequest([Required, StringLength(20)] string Code, [Required, StringLength(50)] string Name, int? AreaId = null);
public record CreateOrderRequest([Required, RegularExpression("^(DineIn|Takeaway)$")] string OrderType, int? TableId);
public record AddItemRequest([Range(1, int.MaxValue)] int ProductId, [Range(1,99)] int Quantity,
    [StringLength(200)] string? Note, [Range(1,long.MaxValue)] long ExpectedOrderVersion);
public record UpdateItemRequest([Range(1,99)] int Quantity, [StringLength(200)] string? Note,
    [Range(1,long.MaxValue)] long ExpectedOrderVersion);
public record VersionRequest([Range(1,long.MaxValue)] long ExpectedOrderVersion);
public record TransferRequest([Range(1,int.MaxValue)] int TableId, [Range(1,long.MaxValue)] long ExpectedOrderVersion);
public record CancelRequest([Required, StringLength(500)] string Reason, [Range(1,long.MaxValue)] long ExpectedOrderVersion);
public record PayRequest([Required, RegularExpression("^(Cash|BankTransfer)$")] string Method,
    decimal? CashReceived, [Range(1,long.MaxValue)] long ExpectedOrderVersion);
public record PageResult<T>(IReadOnlyList<T> Items, int Page, int PageSize, int TotalCount);
public record ItemDto(int Id, int ProductId, string Name, decimal UnitPrice, int Quantity, string? Note,
    string PreparationStatus, decimal LineTotal, string? CancelReason = null, DateTime? CancelledAt = null,
    string? CancelledByName = null, string? CancelledFromStatus = null, bool StockReturned = false, int? PendingCancellationRequestId = null,
    DateTime? SentAt = null, DateTime? StartedAt = null, DateTime? CompletedAt = null, decimal? PreparationMinutes = null);
public record PaymentDto(decimal Amount, string Method, decimal? CashReceived, decimal? ChangeAmount,
    string PaidById, DateTime PaidAt);
public record OrderDto(int Id, string Code, string OrderType, int? TableId, string? TableName, string Status,
    string CreatedById, DateTime CreatedAt, long Version, string? CancelReason, DateTime? CancelledAt,
    IReadOnlyList<ItemDto> Items, decimal Total, PaymentDto? Payment, DateTime? ProformaPrintedAt = null,
    int? MergedIntoOrderId = null, IReadOnlyList<OrderOperationDto>? Operations = null,IReadOnlyList<CancellationSummaryDto>? CancellationRequests = null,decimal? PreparationMinutes = null);
public record CancellationSummaryDto(int Id,string Code,string Status,string Type,string Reason,string RequestedByName,DateTime CreatedAt,
    string? ReviewedByName,DateTime? ReviewedAt,string? ReviewReason);
public record OrderOperationDto(int Id, int SourceOrderId, int TargetOrderId, string SourceTable, string TargetTable,
    string Type, string DetailsJson, DateTime CreatedAt, string CreatedByName);
public record CancelItemRequest([Range(1,long.MaxValue)] long ExpectedOrderVersion, [StringLength(500)] string? Reason,
    [StringLength(40)] string? ApprovalCode = null);
public record MoveItemRequest([Range(1,int.MaxValue)] int ItemId, [Range(1,99)] int Quantity);
public record MoveItemsRequest([Range(1,int.MaxValue)] int TargetTableId, [Range(1,long.MaxValue)] long ExpectedOrderVersion,
    long? ExpectedTargetOrderVersion, [Required,MinLength(1),MaxLength(200)] List<MoveItemRequest> Items);
public record MergeOrderRequest([Range(1,int.MaxValue)] int TargetTableId, [Range(1,long.MaxValue)] long ExpectedOrderVersion,
    [Range(1,long.MaxValue)] long ExpectedTargetOrderVersion);
