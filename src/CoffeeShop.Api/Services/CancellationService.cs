using System.Data;
using CoffeeShop.Api.Data;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Api.Services;
public class CancellationService(AppDbContext db,InventoryService inventory,TimeProvider clock)
{
    private DateTime Now=>clock.GetUtcNow().UtcDateTime;
    public static async Task EnsureUnlocked(AppDbContext db,int orderId,CancellationToken ct,IEnumerable<int>? itemIds=null,bool all=false)
    {
        var ids=itemIds?.ToList()??[];
        if(await db.CancellationRequests.AnyAsync(r=>r.OrderId==orderId && r.Status=="Pending" &&
            (all || r.Type=="Order" || db.CancellationRequestItems.Any(i=>i.CancellationRequestId==r.Id && ids.Contains(i.OrderItemId))),ct))
            throw new BusinessException(409,"CANCELLATION_PENDING","Đơn hoặc món đang chờ bếp duyệt hủy.");
    }
    private async Task<Order> LockOrder(int id,CancellationToken ct)=>
        (await db.Orders.FromSqlInterpolated($"SELECT * FROM Orders WHERE Id={id} FOR UPDATE").ToListAsync(ct)).SingleOrDefault()??throw BusinessException.Missing();
    private static void Access(CancellationRequest r,string userId,bool kitchen)
    {if(!kitchen && r.RequestedById!=userId)throw new BusinessException(403,"FORBIDDEN_REQUEST","Bạn không có quyền xem yêu cầu này.");}
    public async Task<object> Create(int id,CreateCancellationRequest request,string userId,CancellationToken ct)
    {
        var reason=BusinessRules.Text(request.Reason);
        await using var tx=await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted,ct);
        var order=await LockOrder(id,ct);BusinessRules.Open(order,request.ExpectedOrderVersion);
        var active=await db.OrderItems.Where(i=>i.OrderId==id && i.PreparationStatus!="Cancelled").OrderBy(i=>i.Id).ToListAsync(ct);
        var ids=request.WholeOrder?active.Select(i=>i.Id).ToList():request.ItemIds??[];
        if(!request.WholeOrder && (ids.Count==0 || ids.Count>200 || ids.Distinct().Count()!=ids.Count || ids.Any(i=>active.All(a=>a.Id!=i))))
            throw BusinessException.Bad("INVALID_SELECTION","Chọn một hoặc nhiều món còn hiệu lực trong đơn.");
        await EnsureUnlocked(db,id,ct,ids,request.WholeOrder);
        var user=await db.Users.SingleAsync(u=>u.Id==userId,ct);
        var row=new CancellationRequest {Code="HY"+Guid.NewGuid().ToString("N")[..16].ToUpperInvariant(),OrderId=id,OrderCode=order.Code,
            TableName=order.TableId is int t?await db.CafeTables.Where(x=>x.Id==t).Select(x=>x.Name).SingleAsync(ct):"Mang đi",
            Type=request.WholeOrder?"Order":"Items",Reason=reason,RequestedById=userId,RequestedByName=user.FullName,CreatedAt=Now};
        order.Version++;order.ProformaPrintedAt=null;db.CancellationRequests.Add(row);await db.SaveChangesAsync(ct);
        db.CancellationRequestItems.AddRange(active.Where(i=>ids.Contains(i.Id)).Select(i=>new CancellationRequestItem {
            CancellationRequestId=row.Id,OrderItemId=i.Id,ProductName=i.ProductNameSnapshot,Quantity=i.Quantity,UnitPrice=i.UnitPriceSnapshot,PreparationStatus=i.PreparationStatus}));
        db.OrderNotifications.Add(new OrderNotification {CancellationRequestId=row.Id,OrderId=id,Audience="Kitchen",Title="Yêu cầu hủy · "+row.TableName,
            Body=user.FullName+": "+reason,CreatedAt=Now});
        await db.SaveChangesAsync(ct);await tx.CommitAsync(ct);return await Detail(row.Id,userId,true,ct);
    }
    public async Task<object> Review(int id,ReviewCancellationRequest request,string userId,bool admin,CancellationToken ct)
    {
        var reason=BusinessRules.Text(request.Reason);
        var orderId=await db.CancellationRequests.AsNoTracking().Where(r=>r.Id==id).Select(r=>(int?)r.OrderId).SingleOrDefaultAsync(ct)??throw BusinessException.Missing();
        await using var tx=await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted,ct);
        var order=await LockOrder(orderId,ct);
        var row=(await db.CancellationRequests.FromSqlInterpolated($"SELECT * FROM CancellationRequests WHERE Id={id} FOR UPDATE").ToListAsync(ct)).Single();
        if(row.Status!="Pending" || row.Version!=request.ExpectedVersion || order.Status!="Open")throw BusinessException.Conflict("REQUEST_CHANGED");
        if(row.RequestedById==userId)throw new BusinessException(403,"SELF_REVIEW","Người gửi yêu cầu không được tự xác nhận hủy. Cần bếp hoặc quản lý khác phản hồi.");
        var lines=await db.CancellationRequestItems.Where(i=>i.CancellationRequestId==id).OrderBy(i=>i.OrderItemId).ToListAsync(ct);
        var lineIds=lines.Select(i=>i.OrderItemId).ToList();
        var items=await db.OrderItems.Where(i=>i.OrderId==order.Id && lineIds.Contains(i.Id)).ToListAsync(ct);
        if(items.Count!=lines.Count || lines.Any(l=>!items.Any(i=>i.Id==l.OrderItemId && i.Quantity==l.Quantity && i.PreparationStatus==l.PreparationStatus)))
            throw BusinessException.Conflict("REQUEST_ITEMS_CHANGED");
        if(row.Type=="Order" && await db.OrderItems.AnyAsync(i=>i.OrderId==order.Id && i.PreparationStatus!="Cancelled" && !lineIds.Contains(i.Id),ct))
            throw BusinessException.Conflict("REQUEST_ITEMS_CHANGED");
        if(request.Approve)
        {
            // Return only ingredients not started yet, using the original
            // deduction snapshot; all selected lines commit atomically.
            foreach(var item in items.OrderBy(i=>i.Id))
            {
                if(item.PreparationStatus=="Pending")item.StockReturned=await inventory.ReturnCancelledItem(order,item,userId,ct);
                item.CancelledFromStatus=item.PreparationStatus;item.PreparationStatus="Cancelled";
                item.CancelReason=row.Reason;item.CancelledAt=Now;item.CancelledById=userId;
                lines.Single(l=>l.OrderItemId==item.Id).StockReturned=item.StockReturned;
            }
            if(row.Type=="Order")
            {order.Status="Cancelled";order.CancelReason=row.Reason;order.CancelledAt=Now;order.CancelledById=userId;}
        }
        foreach(var line in lines)line.IsPending=false;
        var user=await db.Users.SingleAsync(u=>u.Id==userId,ct);
        row.Status=request.Approve?"Approved":"Rejected";row.ReviewReason=reason;row.ReviewedAt=Now;row.ReviewedById=userId;row.ReviewedByName=user.FullName;row.Version++;
        order.Version++;order.ProformaPrintedAt=null;
        db.OrderNotifications.Add(new OrderNotification {CancellationRequestId=id,OrderId=order.Id,Audience="User",RecipientUserId=row.RequestedById,
            Title=(request.Approve?"Đã đồng ý hủy · ":"Đã từ chối hủy · ")+row.TableName,Body=user.FullName+": "+reason,CreatedAt=Now});
        await db.SaveChangesAsync(ct);await tx.CommitAsync(ct);return await Detail(id,userId,true,ct);
    }
    public async Task<object> Detail(int id,string userId,bool kitchen,CancellationToken ct)
    {
        var row=await db.CancellationRequests.AsNoTracking().SingleOrDefaultAsync(r=>r.Id==id,ct)??throw BusinessException.Missing();Access(row,userId,kitchen);
        var items=await db.CancellationRequestItems.AsNoTracking().Where(i=>i.CancellationRequestId==id).OrderBy(i=>i.Id).ToListAsync(ct);
        return new {row.Id,row.Code,row.OrderId,row.OrderCode,row.TableName,row.Type,row.Status,row.Reason,row.RequestedById,row.RequestedByName,
            createdAt=DateTime.SpecifyKind(row.CreatedAt,DateTimeKind.Utc),row.ReviewedById,row.ReviewedByName,reviewedAt=row.ReviewedAt is DateTime d?(DateTime?)DateTime.SpecifyKind(d,DateTimeKind.Utc):null,
            row.ReviewReason,row.Version,items};
    }
    public async Task<object> List(string userId,bool kitchen,string? status,string? code,int? orderId,DateOnly? fromDate,DateOnly? toDate,int page,CancellationToken ct)
    {
        page=Math.Max(1,page);var q=db.CancellationRequests.AsNoTracking().Where(r=>kitchen || r.RequestedById==userId);
        if(!string.IsNullOrWhiteSpace(status))q=q.Where(r=>r.Status==status);
        if(!string.IsNullOrWhiteSpace(code))q=q.Where(r=>r.Code.Contains(code)||r.OrderCode.Contains(code)||r.TableName.Contains(code));
        if(orderId!=null)q=q.Where(r=>r.OrderId==orderId);
        if(fromDate!=null || toDate!=null){var(start,end)=ReportService.Range(fromDate??toDate!.Value,toDate??fromDate!.Value);q=q.Where(r=>r.CreatedAt>=start && r.CreatedAt<end);}
        var total=await q.CountAsync(ct);
        var rows=await q.OrderByDescending(r=>r.Id).Skip((page-1)*20).Take(20).ToListAsync(ct);
        return new {items=rows,page,pageSize=20,totalCount=total};
    }
    private IQueryable<OrderNotification> VisibleNotifications(string userId,bool kitchen)=>db.OrderNotifications.AsNoTracking().Where(n=>n.RecipientUserId==userId || (kitchen && n.Audience=="Kitchen"));
    public async Task<object> Notifications(string userId,bool kitchen,CancellationToken ct)
    {
        var q=VisibleNotifications(userId,kitchen);
        var unread=await q.CountAsync(n=>!db.NotificationReads.Any(r=>r.NotificationId==n.Id && r.UserId==userId),ct);
        var rows=await q.OrderByDescending(n=>n.Id).Take(30).Select(n=>new{n.Id,n.CancellationRequestId,n.OrderId,n.Title,n.Body,n.CreatedAt,
            isRead=db.NotificationReads.Any(r=>r.NotificationId==n.Id && r.UserId==userId)}).ToListAsync(ct);
        return new {unreadCount=unread,items=rows};
    }
    public async Task MarkRead(int id,string userId,bool kitchen,CancellationToken ct)
    {
        if(!await VisibleNotifications(userId,kitchen).AnyAsync(n=>n.Id==id,ct))throw BusinessException.Missing();
        await db.Database.ExecuteSqlInterpolatedAsync($"INSERT IGNORE INTO NotificationReads(NotificationId,UserId,ReadAt) VALUES({id},{userId},{Now})",ct);
    }
}
