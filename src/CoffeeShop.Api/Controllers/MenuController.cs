using CoffeeShop.Application;
using Microsoft.AspNetCore.Mvc;

namespace CoffeeShop.Api.Controllers;

[ApiController]
[Route("api/v1/menu")]
public sealed class MenuController(IMenuQueries menu) : ControllerBase
{
    [HttpGet("categories")]
    public async Task<ActionResult<IReadOnlyList<CategoryDto>>> Categories(CancellationToken cancellationToken) =>
        Ok(await menu.GetCategoriesAsync(cancellationToken));
}
