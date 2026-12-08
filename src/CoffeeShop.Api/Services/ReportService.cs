using CoffeeShop.Api.Data;
using Microsoft.EntityFrameworkCore;
namespace CoffeeShop.Api.Services;

public class ReportService(AppDbContext db)
{
    public static (DateTime start, DateTime end) Range(DateOnly from, DateOnly to)
    {
        if (from > to || to.DayNumber-from.DayNumber > 365 || to == DateOnly.MaxValue || from == DateOnly.MinValue)
            throw BusinessException.Bad("INVALID_DATE_RANGE", "Chọn khoảng ngày hợp lệ, tối đa 366 ngày.");
        return (DateTime.SpecifyKind(from.ToDateTime(TimeOnly.MinValue).AddHours(-7),DateTimeKind.Utc),
            DateTime.SpecifyKind(to.AddDays(1).ToDateTime(TimeOnly.MinValue).AddHours(-7),DateTimeKind.Utc));
    }
    public async Task<object> Revenue(DateOnly from, DateOnly to, CancellationToken ct)
    {
        var (start,end) = Range(from,to);
        var rows = await (from p in db.Payments.AsNoTracking() join o in db.Orders on p.OrderId equals o.Id
            where o.Status == "Paid" && p.PaidAt >= start && p.PaidAt < end
            select new { p.Amount, p.Method, p.PaidAt, p.ShiftId }).ToListAsync(ct);
        var shifts = await (from s in db.CashShifts.AsNoTracking() join u in db.Users on s.UserId equals u.Id
            select new { s.Id, s.Code, name = u.FullName }).ToListAsync(ct);
        var daily = Enumerable.Range(0,to.DayNumber-from.DayNumber+1).Select(n => {
            var date = from.AddDays(n); var records = rows.Where(r => DateOnly.FromDateTime(r.PaidAt.AddHours(7)) == date).ToList();
            return new { date, revenue = records.Sum(r => r.Amount), orderCount = records.Count };
        }).ToList();
        var byMethod = new[] { "Cash", "BankTransfer" }.Select(method => new { method, revenue = rows.Where(r => r.Method == method).Sum(r => r.Amount), orderCount = rows.Count(r => r.Method == method) });
        var byShift = rows.GroupBy(r => r.ShiftId).Select(g => new { shiftId = g.Key, code = shifts.FirstOrDefault(s => s.Id == g.Key)?.Code ?? "Không thuộc ca (dữ liệu cũ)",
            userName = shifts.FirstOrDefault(s => s.Id == g.Key)?.name ?? "—", revenue = g.Sum(r => r.Amount), orderCount = g.Count() });
        return new { fromDate = from, toDate = to, totalRevenue = rows.Sum(r => r.Amount), paidOrderCount = rows.Count,
            averageOrderValue = rows.Count == 0 ? 0 : decimal.Round(rows.Sum(r => r.Amount)/rows.Count,0), daily, byMethod, byShift };
    }
    public async Task<object> Top(DateOnly from, DateOnly to, int limit, CancellationToken ct)
    {
        if (limit is < 1 or > 20) throw BusinessException.Bad("INVALID_LIMIT", "Giới hạn top món từ 1 đến 20.");
        var (start,end) = Range(from,to);
        return await (from i in db.OrderItems.AsNoTracking() join o in db.Orders on i.OrderId equals o.Id
            join p in db.Payments on o.Id equals p.OrderId join product in db.Products on i.ProductId equals product.Id
            where o.Status == "Paid" && i.PreparationStatus!="Cancelled" && p.PaidAt >= start && p.PaidAt < end
            group new { i, product } by new { i.ProductId, product.Name } into g
            orderby g.Sum(x => x.i.Quantity) descending, g.Key.ProductId
            select new { productId = g.Key.ProductId, name = g.Key.Name, quantity = g.Sum(x => x.i.Quantity), revenue = g.Sum(x => x.i.UnitPriceSnapshot*x.i.Quantity) }).Take(limit).ToListAsync(ct);
    }
    public async Task<object> Stock(CancellationToken ct) => await db.Ingredients.AsNoTracking().Where(i=>i.IsTracked).OrderBy(i => i.Name)
        .Select(i => new { i.Id, i.Name, i.Unit, i.StockQuantity, i.ReorderLevel, i.IsActive, lowStock = i.StockQuantity <= i.ReorderLevel }).ToListAsync(ct);
}
