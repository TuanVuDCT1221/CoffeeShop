using CoffeeShop.Api.Models;

namespace CoffeeShop.Api.Services;

public sealed class BusinessException(int status, string code, string message) : Exception(message)
{
    public int Status { get; } = status;
    public string Code { get; } = code;
    public static BusinessException Bad(string code, string message) => new(400, code, message);
    public static BusinessException Missing() => new(404, "NOT_FOUND", "Không tìm thấy dữ liệu.");
    public static BusinessException Conflict(string code = "STALE_ORDER") => new(409, code, "Dữ liệu đã thay đổi hoặc thao tác bị trùng. Hãy tải lại.");
}
public static class BusinessRules
{
    public static string Text(string value) => string.IsNullOrWhiteSpace(value)
        ? throw BusinessException.Bad("EMPTY_TEXT", "Nội dung không được để trống.") : value.Trim();
    public static void Money(decimal value)
    {
        if (value <= 0 || value > 999999999999999999m || value != decimal.Truncate(value))
            throw BusinessException.Bad("INVALID_MONEY", "Số tiền phải là số nguyên đồng lớn hơn 0, tối đa 18 chữ số.");
    }
    public static decimal Total(IEnumerable<OrderItem> items) => items.Where(x=>x.PreparationStatus!="Cancelled").Sum(x => checked(x.UnitPriceSnapshot * x.Quantity));
    public static decimal? PreparationMinutes(IEnumerable<OrderItem> items)
    {
        var cooking=items.Where(i=>i.PreparationStatus!="Cancelled" && (i.StartedAt!=null || i.PreparationStatus is "Pending" or "Preparing" or "Done")).ToList();
        if(cooking.Count==0 || cooking.Any(i=>i.StartedAt==null || i.CompletedAt==null))return null;
        return decimal.Round((decimal)Math.Max(0,(cooking.Max(i=>i.CompletedAt!.Value)-cooking.Min(i=>i.StartedAt!.Value)).TotalMinutes),2);
    }
    public static decimal? Change(string method, decimal total, decimal? cash)
    {
        Money(total);
        if (method == "BankTransfer")
        {
            if (cash is not null) throw BusinessException.Bad("INVALID_CASH", "Chuyển khoản không nhập tiền mặt.");
            return null;
        }
        if (method != "Cash" || cash is null || cash < total || cash != decimal.Truncate(cash.Value) || cash > 999999999999999999m)
            throw BusinessException.Bad("INSUFFICIENT_CASH", "Tiền khách đưa phải là số nguyên đồng và đủ thanh toán.");
        return cash - total;
    }
    public static void Open(Order order, long version)
    {
        if (order.Status != "Open") throw BusinessException.Conflict("ORDER_CLOSED");
        if (version != order.Version) throw BusinessException.Conflict();
    }
}
