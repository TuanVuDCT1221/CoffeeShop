using System.Data;
using CoffeeShop.Api.Data;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Api.Services;

public partial class OrderService(AppDbContext db, TimeProvider clock, InventoryService inventory, ShiftService shifts)
{
    private DateTime Now => clock.GetUtcNow().UtcDateTime;

    // Every write claims the parent version first. The UPDATE holds the InnoDB
    // row lock until commit and its WHERE Version prevents lost updates.
    private async Task<Order> Claim(int id, long version, CancellationToken ct)
    {
        var order = await db.Orders.SingleOrDefaultAsync(x => x.Id == id, ct) ?? throw BusinessException.Missing();
        BusinessRules.Open(order, version);
        order.Version++;
        await db.SaveChangesAsync(ct);
        return order;
    }

    private async Task<CafeTable> ActiveTable(int id, CancellationToken ct)
    {
        var rows = await db.CafeTables.FromSqlInterpolated($"SELECT * FROM CafeTables WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        var table = rows.SingleOrDefault() ?? throw BusinessException.Missing();
        if (!table.IsActive) throw BusinessException.Bad("TABLE_INACTIVE", "Bàn đã ngừng sử dụng.");
        return table;
    }

    public async Task<OrderDto> Create(CreateOrderRequest request, string userId, CancellationToken ct)
    {
        if (request.OrderType is not ("DineIn" or "Takeaway") ||
            (request.OrderType == "DineIn" ? request.TableId is null or <= 0 : request.TableId is not null))
            throw BusinessException.Bad("INVALID_TABLE", "Tại bàn phải chọn bàn; mang đi không có bàn.");
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        if (request.TableId is int tableId)
        {
            await ActiveTable(tableId, ct);
            if (await db.Orders.AnyAsync(x => x.OpenTableId == tableId, ct)) throw BusinessException.Conflict("TABLE_OCCUPIED");
        }
        var order = new Order { Code = "CF" + Guid.NewGuid().ToString("N")[..24].ToUpperInvariant(),
            OrderType = request.OrderType, TableId = request.TableId, CreatedById = userId, CreatedAt = Now };
        db.Orders.Add(order);
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return await Detail(order.Id, userId, true, ct);
    }

    public async Task<OrderDto> AddItem(int id, AddItemRequest request, string userId, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var claimed = await Claim(id, request.ExpectedOrderVersion, ct); claimed.ProformaPrintedAt = null;
        await CancellationService.EnsureUnlocked(db,id,ct);
        var products = await db.Products.FromSqlInterpolated($"SELECT * FROM Products WHERE Id={request.ProductId} FOR UPDATE").ToListAsync(ct);
        var p = products.SingleOrDefault() ?? throw BusinessException.Missing();
        if (!p.IsActive || !p.IsAvailable || !await db.Categories.AnyAsync(x => x.Id == p.CategoryId && x.IsActive, ct))
            throw BusinessException.Bad("PRODUCT_UNAVAILABLE", "Món hiện không được bán.");
        if (request.Quantity is < 1 or > 99) throw BusinessException.Bad("INVALID_QUANTITY", "Số lượng từ 1 đến 99.");
        db.OrderItems.Add(new OrderItem { OrderId = id, ProductId = p.Id, ProductNameSnapshot = p.Name,
            UnitPriceSnapshot = p.Price, Quantity = request.Quantity, Note = request.Note?.Trim(), CreatedAt = Now });
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return await Detail(id, userId, true, ct);
    }

    private async Task<OrderItem> Item(int id, int itemId, CancellationToken ct) =>
        await db.OrderItems.SingleOrDefaultAsync(x => x.OrderId == id && x.Id == itemId, ct) ?? throw BusinessException.Missing();

    public async Task<OrderDto> UpdateItem(int id, int itemId, UpdateItemRequest request, string userId, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var claimed = await Claim(id, request.ExpectedOrderVersion, ct); claimed.ProformaPrintedAt = null;
        await CancellationService.EnsureUnlocked(db,id,ct,[itemId]);
        var item = await Item(id, itemId, ct);
        if (item.PreparationStatus != "Draft") throw BusinessException.Bad("ITEM_SENT", "Chỉ được sửa món nháp chưa gửi pha chế.");
        if (request.Quantity is < 1 or > 99) throw BusinessException.Bad("INVALID_QUANTITY", "Số lượng từ 1 đến 99.");
        item.Quantity = request.Quantity; item.Note = request.Note?.Trim();
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct);
        return await Detail(id, userId, true, ct);
    }

    public Task DeleteItem(int id,int itemId,long version,CancellationToken ct) => throw new BusinessException(410,"KITCHEN_APPROVAL_REQUIRED","Sử dụng yêu cầu hủy để lưu lịch sử và gửi bếp duyệt.");

    public async Task<OrderDto> Transfer(int id, TransferRequest request, string userId, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var order = await Claim(id, request.ExpectedOrderVersion, ct);
        await CancellationService.EnsureUnlocked(db,id,ct,all:true);
        if (order.OrderType != "DineIn" || order.TableId == request.TableId)
            throw BusinessException.Bad("INVALID_TRANSFER", "Chỉ chuyển đơn tại bàn sang bàn khác.");
        await ActiveTable(request.TableId, ct);
        if (await db.Orders.AnyAsync(x => x.OpenTableId == request.TableId, ct)) throw BusinessException.Conflict("TABLE_OCCUPIED");
        order.TableId = request.TableId; order.ProformaPrintedAt = null;
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct);
        return await Detail(id, userId, true, ct);
    }

    public Task<OrderDto> Cancel(int id,CancelRequest request,string userId,CancellationToken ct) => throw new BusinessException(410,"KITCHEN_APPROVAL_REQUIRED","Sử dụng yêu cầu hủy toàn bộ đơn để bếp duyệt.");

    public async Task<OrderDto> Pay(int id, PayRequest request, string userId, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
        var order = await Claim(id, request.ExpectedOrderVersion, ct);
        await CancellationService.EnsureUnlocked(db,id,ct,all:true);
        var items = await db.OrderItems.Where(x => x.OrderId == id && x.PreparationStatus!="Cancelled").ToListAsync(ct);
        if (items.Count == 0) throw BusinessException.Bad("EMPTY_ORDER", "Đơn chưa có món.");
        if (items.Any(x => x.PreparationStatus != "Delivered")) throw BusinessException.Bad("ITEMS_PENDING", "Cần hoàn tất và xác nhận giao tất cả món trước khi thanh toán.");
        var total = BusinessRules.Total(items);
        var change = BusinessRules.Change(request.Method, total, request.CashReceived);
        var shift = await shifts.LockCurrent(userId,ct); shift.Version++;
        db.Payments.Add(new Payment { OrderId = id, Amount = total, Method = request.Method,
            CashReceived = request.CashReceived, ChangeAmount = change, PaidAt = Now, PaidById = userId, ShiftId=shift.Id });
        order.Status = "Paid";
        await db.SaveChangesAsync(ct); await tx.CommitAsync(ct);
        return await Detail(id, userId, true, ct);
    }

    public async Task<OrderDto> Detail(int id, string userId, bool admin, CancellationToken ct)
    {
        var o = await db.Orders.AsNoTracking().SingleOrDefaultAsync(x => x.Id == id, ct) ?? throw BusinessException.Missing();
        var p = await db.Payments.AsNoTracking().SingleOrDefaultAsync(x => x.OrderId == id, ct);
        // Staff may see all open orders, but closed orders only if they collected today (UTC+7).
        var today = Now.AddHours(7).Date.AddHours(-7);
        if (!admin && o.Status != "Open" && (p is null || p.PaidById != userId || p.PaidAt < today || p.PaidAt >= today.AddDays(1))
            && !await db.CancellationRequests.AnyAsync(r=>r.OrderId==id && (r.RequestedById==userId || r.ReviewedById==userId),ct))
            throw new BusinessException(403, "FORBIDDEN_ORDER", "Bạn không có quyền xem đơn đã đóng này.");
        var items = await db.OrderItems.AsNoTracking().Where(x => x.OrderId == id).OrderBy(x => x.Id).ToListAsync(ct);
        var cancelledByIds=items.Where(i=>i.CancelledById!=null).Select(i=>i.CancelledById!).Distinct().ToList();
        var names=await db.Users.Where(u=>cancelledByIds.Contains(u.Id)).ToDictionaryAsync(u=>u.Id,u=>u.FullName,ct);
        var pending=await db.CancellationRequestItems.Where(i=>i.IsPending && db.OrderItems.Any(x=>x.Id==i.OrderItemId && x.OrderId==id)).ToDictionaryAsync(i=>i.OrderItemId,i=>i.CancellationRequestId,ct);
        var cancellations=await db.CancellationRequests.Where(r=>r.OrderId==id).OrderByDescending(r=>r.Id)
            .Select(r=>new CancellationSummaryDto(r.Id,r.Code,r.Status,r.Type,r.Reason,r.RequestedByName,r.CreatedAt,r.ReviewedByName,r.ReviewedAt,r.ReviewReason)).ToListAsync(ct);
        var operations=await (from op in db.OrderOperations.AsNoTracking()
            join u in db.Users on op.CreatedById equals u.Id
            where op.SourceOrderId==id || op.TargetOrderId==id orderby op.Id
            select new OrderOperationDto(op.Id,op.SourceOrderId,op.TargetOrderId,op.SourceTableName,op.TargetTableName,op.Type,op.DetailsJson,DateTime.SpecifyKind(op.CreatedAt,DateTimeKind.Utc),u.FullName)).ToListAsync(ct);
        var table = o.TableId is int t ? await db.CafeTables.Where(x => x.Id == t).Select(x => x.Name).SingleAsync(ct) : null;
        return new(o.Id, o.Code, o.OrderType, o.TableId, table, o.Status, o.CreatedById,
            DateTime.SpecifyKind(o.CreatedAt, DateTimeKind.Utc), o.Version, o.CancelReason, Utc(o.CancelledAt),
            items.Select(x => new ItemDto(x.Id, x.ProductId, x.ProductNameSnapshot, x.UnitPriceSnapshot,
                x.Quantity, x.Note, x.PreparationStatus, x.PreparationStatus=="Cancelled"?0:x.UnitPriceSnapshot * x.Quantity,
                x.CancelReason,Utc(x.CancelledAt),x.CancelledById is string uid?names.GetValueOrDefault(uid):null,x.CancelledFromStatus,x.StockReturned,pending.GetValueOrDefault(x.Id)==0?null:pending[x.Id],
                Utc(x.SentAt),Utc(x.StartedAt),Utc(x.CompletedAt),x.StartedAt is DateTime start && x.CompletedAt is DateTime end ? decimal.Round((decimal)Math.Max(0,(end-start).TotalMinutes),2):null)).ToList(),
            BusinessRules.Total(items), p is null ? null : new(p.Amount, p.Method, p.CashReceived, p.ChangeAmount, p.PaidById,
                DateTime.SpecifyKind(p.PaidAt, DateTimeKind.Utc)), Utc(o.ProformaPrintedAt),o.MergedIntoOrderId,operations,cancellations,BusinessRules.PreparationMinutes(items));
    }

    public async Task<object> List(string? status, string? code, int page, int pageSize, string userId, bool admin, CancellationToken ct, DateOnly? fromDate=null, DateOnly? toDate=null)
    {
        page = Math.Max(1, page); pageSize = Math.Clamp(pageSize, 1, 100);
        var q = db.Orders.AsNoTracking();
        if (!admin)
        {
            var today = Now.AddHours(7).Date.AddHours(-7);
            q = q.Where(o => o.Status == "Open" || db.Payments.Any(p => p.OrderId == o.Id && p.PaidById == userId && p.PaidAt >= today && p.PaidAt < today.AddDays(1)));
        }
        if (!string.IsNullOrWhiteSpace(status)) q = q.Where(x => x.Status == status);
        if (!string.IsNullOrWhiteSpace(code)) q = q.Where(x => x.Code.Contains(code));
        if (fromDate is not null || toDate is not null)
        {
            var (start,end)=ReportService.Range(fromDate??toDate!.Value,toDate??fromDate!.Value);
            q=q.Where(o=>o.Status=="Paid" ? db.Payments.Any(p=>p.OrderId==o.Id && p.PaidAt>=start && p.PaidAt<end) : o.CreatedAt>=start && o.CreatedAt<end);
        }
        var count = await q.CountAsync(ct);
        var rows = await q.OrderByDescending(x => x.CreatedAt).ThenByDescending(x => x.Id).Skip((page - 1) * pageSize).Take(pageSize)
            .Select(x => new { x.Id, x.Code, x.OrderType, x.TableId, x.Status, x.CreatedAt, x.Version,
                Total = db.OrderItems.Where(i => i.OrderId == x.Id && i.PreparationStatus!="Cancelled").Sum(i => (decimal?)(i.UnitPriceSnapshot * i.Quantity)) ?? 0 }).ToListAsync(ct);
        return new { items = rows, page, pageSize, totalCount = count };
    }

    public async Task<object> Preparation(CancellationToken ct)
    {
        var serverTime=Now;
        var rows=await (
        from i in db.OrderItems.AsNoTracking() join o in db.Orders on i.OrderId equals o.Id
        where o.Status == "Open" && (i.PreparationStatus == "Pending" || i.PreparationStatus == "Preparing" || i.PreparationStatus == "Done")
        orderby i.CreatedAt, i.Id
        select new { itemId = i.Id, orderId = o.Id, orderCode = o.Code, o.TableId, o.OrderType,
            name = i.ProductNameSnapshot, i.Quantity, i.Note, i.CreatedAt, i.PreparationStatus,i.SentAt,i.StartedAt,i.CompletedAt,serverTime, orderVersion = o.Version,
            cancellationPending=db.CancellationRequestItems.Any(r=>r.OrderItemId==i.Id && r.IsPending) }).ToListAsync(ct);
        var ids=rows.Select(r=>r.orderId).Distinct().ToList();
        var allItems=await db.OrderItems.AsNoTracking().Where(i=>ids.Contains(i.OrderId)).ToListAsync(ct);
        var durations=allItems.GroupBy(i=>i.OrderId).ToDictionary(g=>g.Key,g=>BusinessRules.PreparationMinutes(g));
        return rows.Select(r=>new {r.itemId,r.orderId,r.orderCode,r.TableId,r.OrderType,r.name,r.Quantity,r.Note,r.CreatedAt,r.PreparationStatus,
            r.SentAt,r.StartedAt,r.CompletedAt,r.serverTime,r.orderVersion,r.cancellationPending,orderPreparationMinutes=durations.GetValueOrDefault(r.orderId)}).ToList();
    }

    private static DateTime? Utc(DateTime? value) => value is DateTime d ? DateTime.SpecifyKind(d, DateTimeKind.Utc) : null;
}
