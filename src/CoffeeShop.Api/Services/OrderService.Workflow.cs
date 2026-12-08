using System.Data;
using CoffeeShop.Api.DTOs;
using Microsoft.EntityFrameworkCore;
namespace CoffeeShop.Api.Services;
public partial class OrderService
{
    public async Task<OrderDto> Submit(int id,long version,string userId,CancellationToken ct)
    {
        await using var tx=await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted,ct);
        var order=await Claim(id,version,ct);
        var drafts=await db.OrderItems.Where(i=>i.OrderId==id && i.PreparationStatus=="Draft").OrderBy(i=>i.Id).ToListAsync(ct);
        if(drafts.Count==0) throw BusinessException.Bad("NO_DRAFT_ITEMS","Không có món nháp để gửi.");
        await CancellationService.EnsureUnlocked(db,id,ct,drafts.Select(i=>i.Id));
        await inventory.DeductForSubmission(order,drafts,userId,ct);
        var ids=drafts.Select(i=>i.ProductId).Distinct().ToList();
        var products=await db.Products.Where(p=>ids.Contains(p.Id)).ToListAsync(ct);
        foreach(var item in drafts)
        {
            item.SentAt=Now;
            if(products.Single(p=>p.Id==item.ProductId).RequiresPreparation) item.PreparationStatus="Pending";
            else { item.PreparationStatus="Delivered";item.CompletedAt=Now;item.DeliveredAt=Now;item.DeliveredById=userId; }
        }
        await db.SaveChangesAsync(ct);await tx.CommitAsync(ct);return await Detail(id,userId,true,ct);
    }
    public async Task<OrderDto> Prepare(int id,int itemId,PreparationRequest request,string userId,CancellationToken ct)
    {
        await using var tx=await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted,ct);
        await Claim(id,request.ExpectedOrderVersion,ct);
        await CancellationService.EnsureUnlocked(db,id,ct,[itemId]);
        var item=await Item(id,itemId,ct);
        var expected=request.Status switch { "Preparing"=>"Pending","Done"=>"Preparing","Delivered"=>"Done",_=>"" };
        if(expected.Length==0 || item.PreparationStatus!=expected) throw BusinessException.Conflict("INVALID_PREPARATION_TRANSITION");
        item.PreparationStatus=request.Status;
        if(request.Status=="Preparing") {item.StartedAt=Now;item.PreparedById=userId;}
        if(request.Status=="Done") item.CompletedAt=Now;
        if(request.Status=="Delivered") {item.DeliveredAt=Now;item.DeliveredById=userId;}
        await db.SaveChangesAsync(ct);await tx.CommitAsync(ct);return await Detail(id,userId,true,ct);
    }
    public async Task<OrderDto> Proforma(int id,long? version,string userId,CancellationToken ct)
    {
        if(version is long current)
        {
            await using var tx=await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted,ct);
            var order=await Claim(id,current,ct);
            if(!await db.OrderItems.AnyAsync(i=>i.OrderId==id && i.PreparationStatus!="Cancelled",ct)) throw BusinessException.Bad("EMPTY_ORDER","Chưa có món để lập tạm tính.");
            order.ProformaPrintedAt=Now;await db.SaveChangesAsync(ct);await tx.CommitAsync(ct);
        }
        var result=await Detail(id,userId,true,ct);
        if(result.Status!="Open") throw BusinessException.Bad("ORDER_CLOSED","Chỉ tạm tính cho đơn đang mở.");
        return result;
    }
}
