using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
using CoffeeShop.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CoffeeShop.Api.Controllers;

[ApiController, Route("api/categories"), Authorize(Policy = "Operate")]
public class CategoriesController(CatalogService service) : ControllerBase
{
    [HttpGet] public Task<List<Category>> List(CancellationToken ct) => service.Categories(ct);
    [HttpPost, Authorize(Roles = "Admin")] public async Task<IActionResult> Create(CategoryRequest request, CancellationToken ct)
    { var row = await service.SaveCategory(null, request, ct); return Created($"/api/categories/{row.Id}", row); }
    [HttpPut("{id:int}"), Authorize(Roles = "Admin")] public Task<Category> Update(int id, CategoryRequest request, CancellationToken ct) => service.SaveCategory(id, request, ct);
    [HttpPut("{id:int}/active"), Authorize(Roles = "Admin")] public Task<Category> Active(int id, ActiveRequest request, CancellationToken ct) => service.CategoryActive(id, request.IsActive, ct);
}
[ApiController, Route("api/products"), Authorize(Policy = "Operate")]
public class ProductsController(CatalogService service,ProductImageService images) : ControllerBase
{
    [HttpGet] public Task<PageResult<Product>> List(string? search, int? categoryId, CancellationToken ct, int page = 1, int pageSize = 20) => service.Products(search, categoryId, page, pageSize, ct);
    [HttpPost, Authorize(Roles = "Admin")] public async Task<IActionResult> Create(ProductRequest request, CancellationToken ct)
    { var row = await service.SaveProduct(null, request, ct); return Created($"/api/products/{row.Id}", row); }
    [HttpPut("{id:int}"), Authorize(Roles = "Admin")] public Task<Product> Update(int id, ProductRequest request, CancellationToken ct) => service.SaveProduct(id, request, ct);
    [HttpPut("{id:int}/active"), Authorize(Roles = "Admin")] public Task<Product> Active(int id, ActiveRequest request, CancellationToken ct) => service.ProductActive(id, request.IsActive, ct);
    [HttpPut("{id:int}/availability"),Authorize(Policy="Prepare")] public Task<Product> Availability(int id, AvailabilityRequest request, CancellationToken ct) => service.Availability(id, request.IsAvailable, ct);
    [HttpPost("{id:int}/image"),Authorize(Roles="Admin"),RequestSizeLimit(6000000)] public Task<Product> Image(int id,IFormFile file,CancellationToken ct)=>images.Upload(id,file,ct);
    [HttpDelete("{id:int}/image"),Authorize(Roles="Admin")] public Task<Product> RemoveImage(int id,CancellationToken ct)=>images.Remove(id,ct);
}
[ApiController, Route("api/tables"), Authorize(Policy = "Operate")]
public class TablesController(CatalogService service) : ControllerBase
{
    [HttpGet] public Task<object> List(CancellationToken ct) => service.Tables(ct);
    [HttpPost, Authorize(Roles = "Admin")] public async Task<IActionResult> Create(TableRequest request, CancellationToken ct)
    { var row = await service.SaveTable(null, request, ct); return Created($"/api/tables/{row.Id}", row); }
    [HttpPut("{id:int}"), Authorize(Roles = "Admin")] public Task<CafeTable> Update(int id, TableRequest request, CancellationToken ct) => service.SaveTable(id, request, ct);
    [HttpPut("{id:int}/active"), Authorize(Roles = "Admin")] public Task<CafeTable> Active(int id, ActiveRequest request, CancellationToken ct) => service.TableActive(id, request.IsActive, ct);
}
