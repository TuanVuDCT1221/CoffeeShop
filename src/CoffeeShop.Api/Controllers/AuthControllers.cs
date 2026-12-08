using System.Security.Claims;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace CoffeeShop.Api.Controllers;

[ApiController, Route("api/auth")]
public class AuthController(AuthService service) : ControllerBase
{
    [HttpPost("login"), AllowAnonymous] public Task<object> Login(LoginRequest request) => service.Login(request);
    [HttpGet("me"), Authorize] public Task<object> Me() => service.Me(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
    [HttpPut("password"), Authorize] public async Task<IActionResult> Password(ChangePasswordRequest request)
    { await service.ChangePassword(User.FindFirstValue(ClaimTypes.NameIdentifier)!, request); return NoContent(); }
}
[ApiController, Route("api/users"), Authorize(Roles = "Admin")]
public class UsersController(AuthService service) : ControllerBase
{
    [HttpGet] public Task<object> List(CancellationToken ct) => service.StaffList(ct);
    [HttpPost] public async Task<IActionResult> Create(CreateStaffRequest request, CancellationToken ct)
    { var u = await service.CreateStaff(request, ct); return StatusCode(201, u); }
    [HttpPut("{id}")] public Task<object> Update(string id, StaffUpdateRequest request) => service.StaffName(id, request.FullName, request.Role);
    [HttpPut("{id}/active")] public Task<object> Active(string id, ActiveRequest request) => service.StaffActive(id, request.IsActive);
    [HttpPut("{id}/password")] public async Task<IActionResult> Password(string id, PasswordRequest request)
    { await service.ResetPassword(id, request.NewPassword); return NoContent(); }
}
