using System.Security.Claims;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CoffeeShop.Api.Controllers;

[ApiController, Route("api/orders"), Authorize(Policy = "Operate")]
public class OrdersController(OrderService service) : ControllerBase
{
    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;
    private bool Admin => User.IsInRole("Admin");
    [HttpGet] public Task<object> List(string? status, string? code, CancellationToken ct, int page = 1, int pageSize = 20,DateOnly? fromDate=null,DateOnly? toDate=null)
        => service.List(status, code, page, pageSize, UserId, Admin, ct,fromDate,toDate);
    [HttpGet("{id:int}")] public Task<OrderDto> Detail(int id, CancellationToken ct) => service.Detail(id, UserId, Admin, ct);
    [HttpPost,Authorize(Policy="Serve")] public async Task<IActionResult> Create(CreateOrderRequest request, CancellationToken ct)
    {
        var order = await service.Create(request, UserId, ct);
        return CreatedAtAction(nameof(Detail), new { id = order.Id }, order);
    }
    [HttpPost("{id:int}/items"),Authorize(Policy="Serve")] public Task<OrderDto> Add(int id, AddItemRequest request, CancellationToken ct) => service.AddItem(id, request, UserId, ct);
    [HttpPut("{id:int}/items/{itemId:int}"),Authorize(Policy="Serve")] public Task<OrderDto> Update(int id, int itemId, UpdateItemRequest request, CancellationToken ct) => service.UpdateItem(id, itemId, request, UserId, ct);
    [HttpDelete("{id:int}/items/{itemId:int}"),Authorize(Policy="Serve")] public async Task<IActionResult> Delete(int id, int itemId,
        [FromQuery, System.ComponentModel.DataAnnotations.Range(1,long.MaxValue)] long expectedOrderVersion, CancellationToken ct)
    {
        await service.DeleteItem(id, itemId, expectedOrderVersion, ct); return NoContent();
    }
    [HttpPost("{id:int}/submit"),Authorize(Policy="Serve")] public Task<OrderDto> Submit(int id,VersionRequest request,CancellationToken ct)=>service.Submit(id,request.ExpectedOrderVersion,UserId,ct);
    [HttpPut("{id:int}/items/{itemId:int}/preparation")] public Task<OrderDto> Done(int id, int itemId, PreparationRequest request, CancellationToken ct)
    {
        var roles=request.Status=="Delivered" ? Permissions.ServeRoles : Permissions.PrepareRoles;
        if(!roles.Any(User.IsInRole)) throw new BusinessException(403,"FORBIDDEN","Bạn không có quyền thực hiện bước này.");
        return service.Prepare(id,itemId,request,UserId,ct);
    }
    [HttpPost("{id:int}/transfer"),Authorize(Policy="Serve")] public Task<OrderDto> Transfer(int id, TransferRequest request, CancellationToken ct) => service.Transfer(id, request, UserId, ct);
    [HttpPost("{id:int}/merge"),Authorize(Policy="Serve")] public Task<OrderDto> Merge(int id,MergeOrderRequest request,CancellationToken ct)=>service.Merge(id,request,UserId,ct);
    [HttpPost("{id:int}/split"),Authorize(Policy="Serve")] public Task<OrderDto> Split(int id,MoveItemsRequest request,CancellationToken ct)=>service.Split(id,request,UserId,ct);
    [HttpPost("{id:int}/items/{itemId:int}/cancel"),Authorize(Policy="Serve")] public Task<OrderDto> CancelItem(int id,int itemId,CancelItemRequest request,CancellationToken ct)=>service.CancelItem(id,itemId,request,UserId,ct);
    [HttpPost("{id:int}/items/{itemId:int}/cancellation-code"),Authorize(Roles="Admin")] public Task<object> Code(int id,int itemId,VersionRequest request,CancellationToken ct)=>service.IssueCancellationCode(id,itemId,request.ExpectedOrderVersion,UserId,ct);
    [HttpPost("{id:int}/cancel"), Authorize(Roles = "Admin")] public Task<OrderDto> Cancel(int id, CancelRequest request, CancellationToken ct) => service.Cancel(id, request, UserId, ct);
    [HttpPost("{id:int}/payment"),Authorize(Policy="Cashier")] public Task<OrderDto> Pay(int id, PayRequest request, CancellationToken ct) => service.Pay(id, request, UserId, ct);
    [HttpGet("{id:int}/proforma"),Authorize(Policy="Cashier")] public Task<OrderDto> Preview(int id,CancellationToken ct)=>service.Proforma(id,null,UserId,ct);
    [HttpPost("{id:int}/proforma"),Authorize(Policy="Cashier")] public Task<OrderDto> PrintProforma(int id,VersionRequest request,CancellationToken ct)=>service.Proforma(id,request.ExpectedOrderVersion,UserId,ct);
    [HttpGet("{id:int}/receipt"),Authorize(Policy="Cashier")] public async Task<OrderDto> Receipt(int id, CancellationToken ct)
    {
        var o = await service.Detail(id, UserId, Admin, ct);
        if (o.Status != "Paid") throw BusinessException.Bad("NOT_PAID", "Chỉ in phiếu của đơn đã thanh toán.");
        return o;
    }
}

[ApiController, Route("api/preparation"), Authorize(Policy = "Prepare")]
public class PreparationController(OrderService service) : ControllerBase
{
    [HttpGet("items")] public Task<object> Items(CancellationToken ct) => service.Preparation(ct);
}
