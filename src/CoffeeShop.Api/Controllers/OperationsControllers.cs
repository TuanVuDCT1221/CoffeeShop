using System.Security.Claims;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
namespace CoffeeShop.Api.Controllers;

[ApiController,Route("api/areas"),Authorize(Policy="Operate")]
public class AreasController(OperationSettingsService service) : ControllerBase
{
    [HttpGet] public Task<List<Models.Area>> List(CancellationToken ct)=>service.Areas(ct);
    [HttpPost,Authorize(Roles="Admin")] public async Task<IActionResult> Create(CategoryRequest r,CancellationToken ct)=>StatusCode(201,await service.Area(null,r,ct));
    [HttpPut("{id:int}"),Authorize(Roles="Admin")] public Task<Models.Area> Update(int id,CategoryRequest r,CancellationToken ct)=>service.Area(id,r,ct);
    [HttpPut("{id:int}/active"),Authorize(Roles="Admin")] public Task<Models.Area> Active(int id,ActiveRequest r,CancellationToken ct)=>service.AreaActive(id,r.IsActive,ct);
}
[ApiController,Route("api/shifts"),Authorize(Policy="Cashier")]
public class ShiftsController(ShiftService service):ControllerBase
{
    private string Uid=>User.FindFirstValue(ClaimTypes.NameIdentifier)!;
    [HttpGet] public Task<object> List(CancellationToken ct,int page=1)=>service.List(Uid,User.IsInRole("Admin"),ct,page);
    [HttpGet("current")] public async Task<IActionResult> Current(CancellationToken ct)=>Ok(await service.Current(Uid,ct));
    [HttpGet("{id:int}")] public Task<object> Detail(int id,CancellationToken ct)=>service.Detail(id,Uid,User.IsInRole("Admin"),ct);
    [HttpPost] public async Task<IActionResult> Open(OpenShiftRequest r,CancellationToken ct)=>StatusCode(201,await service.Open(Uid,r.OpeningCash,ct));
    [HttpPost("{id:int}/movements")] public Task<object> Movement(int id,CashMovementRequest r,CancellationToken ct)=>service.Movement(id,r,Uid,User.IsInRole("Admin"),ct);
    [HttpPost("{id:int}/close")] public Task<object> Close(int id,CloseShiftRequest r,CancellationToken ct)=>service.Close(id,r,Uid,User.IsInRole("Admin"),ct);
}
[ApiController,Route("api/inventory"),Authorize(Roles="Admin")]
public class InventoryController(InventoryService service):ControllerBase
{
    private string Uid=>User.FindFirstValue(ClaimTypes.NameIdentifier)!;
    [HttpGet("ingredients")] public Task<List<Models.Ingredient>> Ingredients(CancellationToken ct)=>service.Ingredients(ct);
    [HttpPost("ingredients")] public async Task<IActionResult> CreateIngredient(IngredientRequest r,CancellationToken ct)=>StatusCode(201,await service.SaveIngredient(null,r,ct));
    [HttpPut("ingredients/{id:int}")] public Task<Models.Ingredient> Ingredient(int id,IngredientRequest r,CancellationToken ct)=>service.SaveIngredient(id,r,ct);
    [HttpGet("recipes/{productId:int}")] public Task<object> Recipe(int productId,CancellationToken ct)=>service.Recipe(productId,ct);
    [HttpPut("recipes/{productId:int}")] public Task<object> SaveRecipe(int productId,RecipeRequest r,CancellationToken ct)=>service.SaveRecipe(productId,r,ct);
    [HttpGet("receipts")] public Task<object> Receipts(CancellationToken ct,int page=1)=>service.Receipts(ct,page);
    [HttpGet("receipts/{id:int}")] public Task<object> Receipt(int id,CancellationToken ct)=>service.Receipt(id,ct);
    [HttpPost("receipts")] public async Task<IActionResult> CreateReceipt(GoodsReceiptRequest r,CancellationToken ct)=>StatusCode(201,await service.CreateReceipt(r,Uid,ct));
    [HttpPost("receipts/{id:int}/confirm")] public Task<object> ConfirmReceipt(int id,DocumentVersionRequest r,CancellationToken ct)=>service.ConfirmReceipt(id,r.ExpectedVersion,Uid,ct);
    [HttpGet("stocktakes")] public Task<object> Stocktakes(CancellationToken ct,int page=1)=>service.Stocktakes(ct,page);
    [HttpGet("stocktakes/{id:int}")] public Task<object> Stocktake(int id,CancellationToken ct)=>service.Stocktake(id,ct);
    [HttpPost("stocktakes")] public async Task<IActionResult> CreateStocktake(StocktakeRequest r,CancellationToken ct)=>StatusCode(201,await service.SaveStocktake(null,r,Uid,ct));
    [HttpPut("stocktakes/{id:int}")] public Task<object> UpdateStocktake(int id,StocktakeRequest r,CancellationToken ct)=>service.SaveStocktake(id,r,Uid,ct);
    [HttpPost("stocktakes/{id:int}/confirm")] public Task<object> ConfirmStocktake(int id,DocumentVersionRequest r,CancellationToken ct)=>service.ConfirmStocktake(id,r.ExpectedVersion,Uid,false,ct);
    [HttpPost("stocktakes/{id:int}/refresh")] public Task<object> RefreshStocktake(int id,DocumentVersionRequest r,CancellationToken ct)=>service.ConfirmStocktake(id,r.ExpectedVersion,Uid,true,ct);
    [HttpGet("movements")] public Task<object> Movements(int? ingredientId,CancellationToken ct,int page=1)=>service.Movements(ingredientId,ct,page);
}
[ApiController,Route("api/reports"),Authorize(Roles="Admin")]
public class ReportsController(ReportService service):ControllerBase
{
    [HttpGet("revenue")] public Task<object> Revenue([FromQuery,System.ComponentModel.DataAnnotations.Required] DateOnly? fromDate,
        [FromQuery,System.ComponentModel.DataAnnotations.Required] DateOnly? toDate,CancellationToken ct)=>service.Revenue(fromDate!.Value,toDate!.Value,ct);
    [HttpGet("top-products")] public Task<object> Top([FromQuery,System.ComponentModel.DataAnnotations.Required] DateOnly? fromDate,
        [FromQuery,System.ComponentModel.DataAnnotations.Required] DateOnly? toDate,CancellationToken ct,int limit=5)=>service.Top(fromDate!.Value,toDate!.Value,limit,ct);
    [HttpGet("stock")] public Task<object> Stock(CancellationToken ct)=>service.Stock(ct);
}
[ApiController,Route("api/settings/payment"),Authorize(Policy="Cashier")]
public class PaymentSettingsController(OperationSettingsService service):ControllerBase
{
    [HttpGet] public Task<Models.ShopSetting> Get(CancellationToken ct)=>service.Payment(ct);
    [HttpPut,Authorize(Roles="Admin")] public Task<Models.ShopSetting> Update(PaymentSettingRequest r,CancellationToken ct)=>service.SavePayment(r,ct);
    [HttpPost("qr"),Authorize(Roles="Admin"),RequestSizeLimit(2200000)] public Task<Models.ShopSetting> Qr(IFormFile file,CancellationToken ct)=>service.Qr(file,ct);
}
