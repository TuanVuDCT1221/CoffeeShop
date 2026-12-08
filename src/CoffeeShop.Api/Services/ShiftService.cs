using System.Data;
using CoffeeShop.Api.Data;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;
namespace CoffeeShop.Api.Services;

public class ShiftService(AppDbContext db, TimeProvider clock)
{
    public static void NonNegativeMoney(decimal amount)
    {
        if (amount < 0 || amount != decimal.Truncate(amount) || amount > 999999999999999999m)
            throw BusinessException.Bad("INVALID_MONEY", "Số tiền phải là số nguyên đồng không âm.");
    }
    public async Task<CashShift> LockCurrent(string userId, CancellationToken ct)
    {
        var rows = await db.CashShifts.FromSqlInterpolated($"SELECT * FROM CashShifts WHERE UserId={userId} AND Status='Open' FOR UPDATE").ToListAsync(ct);
        return rows.SingleOrDefault() ?? throw BusinessException.Bad("SHIFT_REQUIRED", "Bạn cần mở ca thu ngân trước khi thu tiền.");
    }
    private async Task<CashShift> Lock(int id, string userId, bool admin, long version, CancellationToken ct)
    {
        var rows = await db.CashShifts.FromSqlInterpolated($"SELECT * FROM CashShifts WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        var shift = rows.SingleOrDefault() ?? throw BusinessException.Missing();
        if (!admin && shift.UserId != userId) throw new BusinessException(403, "FORBIDDEN_SHIFT", "Bạn chỉ được xử lý ca của mình.");
        if (shift.Status != "Open" || shift.Version != version) throw BusinessException.Conflict("SHIFT_CHANGED");
        shift.Version++; return shift;
    }
    private async Task<(decimal cash, decimal bank, decimal incoming, decimal outgoing)> Totals(int id, CancellationToken ct)
    {
        var cash = await db.Payments.Where(p => p.ShiftId == id && p.Method == "Cash").SumAsync(p => (decimal?)p.Amount, ct) ?? 0;
        var bank = await db.Payments.Where(p => p.ShiftId == id && p.Method == "BankTransfer").SumAsync(p => (decimal?)p.Amount, ct) ?? 0;
        var incoming = await db.CashMovements.Where(p => p.ShiftId == id && p.Type == "In").SumAsync(p => (decimal?)p.Amount, ct) ?? 0;
        var outgoing = await db.CashMovements.Where(p => p.ShiftId == id && p.Type == "Out").SumAsync(p => (decimal?)p.Amount, ct) ?? 0;
        return (cash, bank, incoming, outgoing);
    }
    public async Task<object> Detail(int id, string userId, bool admin, CancellationToken ct)
    {
        var s = await db.CashShifts.AsNoTracking().SingleOrDefaultAsync(x => x.Id == id, ct) ?? throw BusinessException.Missing();
        if (!admin && s.UserId != userId) throw new BusinessException(403,"FORBIDDEN_SHIFT","Bạn chỉ được xem ca của mình.");
        var totals = await Totals(id, ct);
        var movements = await db.CashMovements.AsNoTracking().Where(m => m.ShiftId == id).OrderByDescending(m => m.Id).ToListAsync(ct);
        var name = await db.Users.Where(u => u.Id == s.UserId).Select(u => u.FullName).SingleAsync(ct);
        return new { s.Id, s.Code, s.UserId, userName = name, s.Status, s.OpenedAt, s.OpeningCash, s.ClosedAt, s.Version,
            cashSales = totals.cash, bankSales = totals.bank, cashIn = totals.incoming, cashOut = totals.outgoing,
            expectedCash = s.ExpectedCash ?? s.OpeningCash + totals.cash + totals.incoming - totals.outgoing,
            s.CountedCash, s.Difference, movements };
    }
    public async Task<object?> Current(string userId, CancellationToken ct)
    {
        var id = await db.CashShifts.Where(s => s.UserId == userId && s.Status == "Open").Select(s => (int?)s.Id).SingleOrDefaultAsync(ct);
        return id is int key ? await Detail(key, userId, false, ct) : null;
    }
    public async Task<object> List(string userId, bool admin, CancellationToken ct, int page = 1)
    {
        page = Math.Max(1, page); var q = db.CashShifts.AsNoTracking().Where(s => admin || s.UserId == userId);
        var total = await q.CountAsync(ct);
        var items = await (from s in q join u in db.Users on s.UserId equals u.Id orderby s.Id descending
            select new { s.Id, s.Code, s.UserId, userName = u.FullName, s.Status, s.OpenedAt, s.ClosedAt, s.OpeningCash, s.ExpectedCash, s.CountedCash, s.Difference, s.Version })
            .Skip((page-1)*20).Take(20).ToListAsync(ct);
        return new { items, page, pageSize = 20, totalCount = total };
    }
    public async Task<object> Open(string userId, decimal opening, CancellationToken ct)
    {
        NonNegativeMoney(opening);
        if (await db.CashShifts.AnyAsync(s => s.UserId == userId && s.Status == "Open", ct)) throw BusinessException.Conflict("SHIFT_ALREADY_OPEN");
        var s = new CashShift { Code = "CA" + Guid.NewGuid().ToString("N")[..20], UserId = userId, OpenedAt = clock.GetUtcNow().UtcDateTime, OpeningCash = opening };
        db.CashShifts.Add(s); await db.SaveChangesAsync(ct); return await Detail(s.Id, userId, false, ct);
    }
    public async Task<object> Movement(int id, CashMovementRequest request, string userId, bool admin, CancellationToken ct)
    {
        BusinessRules.Money(request.Amount);
        if (request.Type is not ("In" or "Out")) throw BusinessException.Bad("INVALID_TYPE", "Chọn Thu hoặc Chi.");
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var s = await Lock(id, userId, admin, request.ExpectedVersion, ct);
        var totals = await Totals(id, ct);
        if (request.Type == "Out" && request.Amount > s.OpeningCash + totals.cash + totals.incoming - totals.outgoing)
            throw BusinessException.Bad("INSUFFICIENT_CASH", "Số chi vượt tiền mặt dự kiến trong ca.");
        db.CashMovements.Add(new CashMovement { ShiftId = id, Type = request.Type, Amount = request.Amount,
            Reason = BusinessRules.Text(request.Reason), CreatedAt = clock.GetUtcNow().UtcDateTime, CreatedById = userId });
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return await Detail(id, userId, admin, ct);
    }
    public async Task<object> Close(int id, CloseShiftRequest request, string userId, bool admin, CancellationToken ct)
    {
        NonNegativeMoney(request.CountedCash);
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var s = await Lock(id, userId, admin, request.ExpectedVersion, ct);
        var totals = await Totals(id, ct);
        s.ExpectedCash = s.OpeningCash + totals.cash + totals.incoming - totals.outgoing;
        s.CountedCash = request.CountedCash; s.Difference = request.CountedCash - s.ExpectedCash;
        s.Status = "Closed"; s.ClosedAt = clock.GetUtcNow().UtcDateTime;
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return await Detail(id, userId, admin, ct);
    }
}
