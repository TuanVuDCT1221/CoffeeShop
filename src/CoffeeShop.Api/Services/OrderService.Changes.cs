using System.Data;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Api.Services;
public partial class OrderService
{
    private async Task<Order> LockOrder(int id,CancellationToken ct)
    {
        var rows=await db.Orders.FromSqlInterpolated($"SELECT * FROM Orders WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        return rows.SingleOrDefault()??throw BusinessException.Missing();
    }
    public Task<object> IssueCancellationCode(int id,int itemId,long version,string userId,CancellationToken ct) => throw new BusinessException(410,"KITCHEN_APPROVAL_REQUIRED","Sử dụng yêu cầu hủy để bếp duyệt.");
    public Task<OrderDto> CancelItem(int id,int itemId,CancelItemRequest request,string userId,CancellationToken ct) => throw new BusinessException(410,"KITCHEN_APPROVAL_REQUIRED","Sử dụng yêu cầu hủy để bếp duyệt.");
    public Task<OrderDto> Merge(int id,MergeOrderRequest request,string userId,CancellationToken ct) =>
        MoveItems(id,request.TargetTableId,request.ExpectedOrderVersion,request.ExpectedTargetOrderVersion,null,userId,ct);
    public Task<OrderDto> Split(int id,MoveItemsRequest request,string userId,CancellationToken ct) =>
        MoveItems(id,request.TargetTableId,request.ExpectedOrderVersion,request.ExpectedTargetOrderVersion,request.Items,userId,ct);

    private async Task<OrderDto> MoveItems(int id,int targetTableId,long version,long? targetVersion,List<MoveItemRequest>? selection,string userId,CancellationToken ct)
    {
        var merging=selection is null;
        if(selection is not null && (selection.Count==0 || selection.Select(i=>i.ItemId).Distinct().Count()!=selection.Count))
            throw BusinessException.Bad("INVALID_SELECTION","Chọn ít nhất một món và không trùng dòng.");
        await using var tx=await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted,ct);
        var targetId=await db.Orders.AsNoTracking().Where(o=>o.OpenTableId==targetTableId).Select(o=>(int?)o.Id).SingleOrDefaultAsync(ct);
        if(targetId==id)throw BusinessException.Bad("SAME_TABLE","Chọn một bàn khác.");
        // Lock both orders by ID, then the destination table. Both versions are
        // checked so payment/preparation/movement cannot race this operation.
        var locked=new Dictionary<int,Order>();
        foreach(var key in new[]{(int?)id,targetId}.Where(k=>k!=null).Select(k=>k!.Value).Distinct().Order())locked[key]=await LockOrder(key,ct);
        var source=locked[id];BusinessRules.Open(source,version);
        await CancellationService.EnsureUnlocked(db,id,ct,all:true);
        if(source.OrderType!="DineIn" || source.TableId==targetTableId)throw BusinessException.Bad("INVALID_TRANSFER","Chỉ chuyển món giữa hai bàn khác nhau.");
        var targetTable=await ActiveTable(targetTableId,ct);
        var sourceTableName=await db.CafeTables.Where(t=>t.Id==source.TableId).Select(t=>t.Name).SingleAsync(ct);
        var actual=await db.Orders.AsNoTracking().Where(o=>o.OpenTableId==targetTableId).Select(o=>(int?)o.Id).SingleOrDefaultAsync(ct);
        if(actual!=targetId)throw BusinessException.Conflict("TARGET_CHANGED");
        Order target;
        if(targetId is int keyId)
        {
            target=locked[keyId];
            await CancellationService.EnsureUnlocked(db,keyId,ct,all:true);
            if(targetVersion is null)throw BusinessException.Conflict("TARGET_VERSION_REQUIRED");
            BusinessRules.Open(target,targetVersion.Value);
            if(target.TableId!=targetTableId)throw BusinessException.Conflict("TARGET_CHANGED");
            target.Version++;
        }
        else
        {
            if(targetVersion!=null)throw BusinessException.Conflict("TARGET_CHANGED");
            if(selection is null)throw BusinessException.Bad("MERGE_REQUIRES_ORDER","Bàn nhận gộp phải có đơn đang phục vụ.");
            target=new Order {Code="CF"+Guid.NewGuid().ToString("N")[..24].ToUpperInvariant(),OrderType="DineIn",TableId=targetTableId,CreatedById=userId,CreatedAt=Now};
            db.Orders.Add(target);await db.SaveChangesAsync(ct);
        }
        var items=await db.OrderItems.Where(i=>i.OrderId==id && i.PreparationStatus!="Cancelled").OrderBy(i=>i.Id).ToListAsync(ct);
        selection??=items.Select(i=>new MoveItemRequest(i.Id,i.Quantity)).ToList();
        if(selection.Count==0)throw BusinessException.Bad("EMPTY_SELECTION","Đơn không có món để chuyển.");
        var audit=new List<object>();
        foreach(var selected in selection.OrderBy(i=>i.ItemId))
        {
            var item=items.SingleOrDefault(i=>i.Id==selected.ItemId)??throw BusinessException.Bad("INVALID_ITEM","Món không thuộc đơn hoặc đã hủy.");
            if(selected.Quantity<1 || selected.Quantity>item.Quantity)throw BusinessException.Bad("INVALID_QUANTITY","Số lượng tách vượt số món trong đơn.");
            var originalId=item.Id;
            var destinationId=item.Id;
            if(selected.Quantity==item.Quantity)item.OrderId=target.Id;
            else
            {
                var originalQuantity=item.Quantity;
                var copy=new OrderItem {OrderId=target.Id,ProductId=item.ProductId,ProductNameSnapshot=item.ProductNameSnapshot,UnitPriceSnapshot=item.UnitPriceSnapshot,
                    Quantity=selected.Quantity,Note=item.Note,CreatedAt=item.CreatedAt,PreparationStatus=item.PreparationStatus,StockDeducted=item.StockDeducted,
                    SentAt=item.SentAt,StartedAt=item.StartedAt,CompletedAt=item.CompletedAt,DeliveredAt=item.DeliveredAt,PreparedById=item.PreparedById,DeliveredById=item.DeliveredById};
                item.Quantity-=selected.Quantity;db.OrderItems.Add(copy);await db.SaveChangesAsync(ct);destinationId=copy.Id;
                var stock=await db.OrderItemStocks.Where(s=>s.OrderItemId==originalId).ToListAsync(ct);
                foreach(var row in stock)
                {
                    var moved=row.Quantity/originalQuantity*selected.Quantity;
                    row.Quantity-=moved;
                    db.OrderItemStocks.Add(new OrderItemStock {OrderItemId=copy.Id,IngredientId=row.IngredientId,Quantity=moved});
                }
            }
            audit.Add(new {sourceItemId=originalId,targetItemId=destinationId,name=item.ProductNameSnapshot,quantity=selected.Quantity,unitPrice=item.UnitPriceSnapshot,status=item.PreparationStatus});
        }
        source.Version++;source.ProformaPrintedAt=null;target.ProformaPrintedAt=null;
        await db.SaveChangesAsync(ct);
        if(!await db.OrderItems.AnyAsync(i=>i.OrderId==id && i.PreparationStatus!="Cancelled",ct))
        {source.Status="Merged";source.MergedIntoOrderId=target.Id;}
        db.OrderOperations.Add(new OrderOperation {SourceOrderId=id,TargetOrderId=target.Id,Type=merging?"Merge":"Split",
            SourceTableName=sourceTableName,TargetTableName=targetTable.Name,
            DetailsJson=JsonSerializer.Serialize(audit),CreatedAt=Now,CreatedById=userId});
        await db.SaveChangesAsync(ct);await tx.CommitAsync(ct);return await Detail(target.Id,userId,true,ct);
    }
}
