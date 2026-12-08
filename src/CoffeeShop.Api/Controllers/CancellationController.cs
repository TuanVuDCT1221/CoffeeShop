using System.Security.Claims;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
namespace CoffeeShop.Api.Controllers;
[ApiController,Authorize(Policy="Operate")]
public class CancellationController(CancellationService service):ControllerBase
{
    private string Uid=>User.FindFirstValue(ClaimTypes.NameIdentifier)!;
    private bool Kitchen=>Permissions.PrepareRoles.Any(User.IsInRole);
    [HttpPost("api/orders/{id:int}/cancellation-requests"),Authorize(Policy="RequestCancellation")]
    public async Task<IActionResult> Create(int id,CreateCancellationRequest r,CancellationToken ct)=>StatusCode(201,await service.Create(id,r,Uid,ct));
    [HttpGet("api/cancellation-requests")]
    public Task<object> List(CancellationToken ct,string? status=null,string? code=null,int? orderId=null,DateOnly? fromDate=null,DateOnly? toDate=null,int page=1)=>service.List(Uid,Kitchen,status,code,orderId,fromDate,toDate,page,ct);
    [HttpGet("api/cancellation-requests/{id:int}")]
    public Task<object> Detail(int id,CancellationToken ct)=>service.Detail(id,Uid,Kitchen,ct);
    [HttpPost("api/cancellation-requests/{id:int}/review"),Authorize(Policy="Prepare")]
    public Task<object> Review(int id,ReviewCancellationRequest r,CancellationToken ct)=>service.Review(id,r,Uid,User.IsInRole("Admin"),ct);
    [HttpGet("api/notifications")]
    public Task<object> Notifications(CancellationToken ct)=>service.Notifications(Uid,Kitchen,ct);
    [HttpPost("api/notifications/{id:int}/read")]
    public async Task<IActionResult> Read(int id,CancellationToken ct){await service.MarkRead(id,Uid,Kitchen,ct);return NoContent();}
}
