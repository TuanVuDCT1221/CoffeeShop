using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using CoffeeShop.Api.Data;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;

namespace CoffeeShop.Api.Services;

public class AuthService(UserManager<ApplicationUser> users, AppDbContext db, IConfiguration config, TimeProvider clock)
{
    public static void Check(IdentityResult result)
    {
        if (!result.Succeeded) throw BusinessException.Bad("IDENTITY_VALIDATION", string.Join(" ", result.Errors.Select(x => x.Description)));
    }
    public async Task<object> Login(LoginRequest request)
    {
        var user = await users.FindByNameAsync(request.UserName.Trim());
        if (user is null || !user.IsActive || await users.IsLockedOutAsync(user)) throw InvalidLogin();
        if (!await users.CheckPasswordAsync(user, request.Password))
        { await users.AccessFailedAsync(user); throw InvalidLogin(); }
        await users.ResetAccessFailedCountAsync(user);
        var roles = await users.GetRolesAsync(user);
        var expires = clock.GetUtcNow().AddMinutes(60).UtcDateTime;
        var claims = new List<Claim> { new(ClaimTypes.NameIdentifier, user.Id), new(ClaimTypes.Name, user.UserName!),
            new("stamp", user.SecurityStamp ?? ""), new(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()) };
        claims.AddRange(roles.Select(role => new Claim(ClaimTypes.Role, role)));
        var jwt = new JwtSecurityToken(config["Jwt:Issuer"], config["Jwt:Audience"], claims,
            notBefore: clock.GetUtcNow().UtcDateTime, expires: expires,
            signingCredentials: new SigningCredentials(new SymmetricSecurityKey(Encoding.UTF8.GetBytes(config["Jwt:Key"]!)), SecurityAlgorithms.HmacSha256));
        return new { accessToken = new JwtSecurityTokenHandler().WriteToken(jwt), expiresAt = expires,
            user = new { user.Id, user.UserName, user.FullName, roles } };
    }
    private static BusinessException InvalidLogin() => new(401, "INVALID_LOGIN", "Thông tin đăng nhập không hợp lệ hoặc tài khoản đang bị khóa.");
    public async Task<object> Me(string id)
    {
        var u = await users.FindByIdAsync(id) ?? throw BusinessException.Missing();
        return new { u.Id, u.UserName, u.FullName, u.IsActive, roles = await users.GetRolesAsync(u) };
    }
    public async Task ChangePassword(string id, ChangePasswordRequest request)
    {
        var u = await users.FindByIdAsync(id) ?? throw BusinessException.Missing();
        Check(await users.ChangePasswordAsync(u, request.CurrentPassword, request.NewPassword));
    }
    public async Task<object> StaffList(CancellationToken ct)
    {
        var rows = await (from u in db.Users.AsNoTracking() join ur in db.UserRoles on u.Id equals ur.UserId
            join r in db.Roles on ur.RoleId equals r.Id where Permissions.EmployeeRoles.Contains(r.Name!)
            orderby u.UserName select new { u.Id, u.UserName, u.FullName, u.IsActive, role = r.Name }).ToListAsync(ct);
        return rows.GroupBy(x => x.Id).Select(g => new { g.First().Id, g.First().UserName, g.First().FullName, g.First().IsActive,
            role = g.First().role, roles = g.Select(x => x.role).ToArray() });
    }
    public async Task<object> CreateStaff(CreateStaffRequest request, CancellationToken ct)
    {
        if (!Permissions.EmployeeRoles.Contains(request.Role)) throw BusinessException.Bad("INVALID_ROLE", "Chọn nhiệm vụ nhân viên hợp lệ.");
        await using var tx = await db.Database.BeginTransactionAsync(ct);
        var u = new ApplicationUser { UserName = BusinessRules.Text(request.UserName), FullName = BusinessRules.Text(request.FullName) };
        Check(await users.CreateAsync(u, request.Password));
        Check(await users.AddToRoleAsync(u, request.Role));
        await tx.CommitAsync(ct); return await Me(u.Id);
    }
    private async Task<ApplicationUser> Staff(string id)
    {
        var u = await users.FindByIdAsync(id) ?? throw BusinessException.Missing();
        if (!(await users.GetRolesAsync(u)).Intersect(Permissions.EmployeeRoles).Any() || await users.IsInRoleAsync(u, "Admin"))
            throw BusinessException.Bad("STAFF_ONLY", "Màn hình nhân viên chỉ quản lý tài khoản Staff.");
        return u;
    }
    public async Task<object> StaffName(string id, string name, string? role = null)
    {
        if (role is not null && !Permissions.EmployeeRoles.Contains(role)) throw BusinessException.Bad("INVALID_ROLE", "Không thể gán quyền quản lý từ màn hình nhân viên.");
        await using var tx = await db.Database.BeginTransactionAsync();
        var u = await Staff(id); u.FullName = BusinessRules.Text(name); Check(await users.UpdateAsync(u));
        if (role is not null)
        {
            var oldRoles = await users.GetRolesAsync(u);
            if (oldRoles.Count != 1 || oldRoles[0] != role)
            {
                Check(await users.RemoveFromRolesAsync(u,oldRoles)); Check(await users.AddToRoleAsync(u,role));
                Check(await users.UpdateSecurityStampAsync(u));
            }
        }
        await tx.CommitAsync(); return await Me(id);
    }
    public async Task<object> StaffActive(string id, bool active)
    { var u = await Staff(id); u.IsActive = active; Check(await users.UpdateAsync(u)); Check(await users.UpdateSecurityStampAsync(u)); return await Me(id); }
    public async Task ResetPassword(string id, string password)
    {
        var u = await Staff(id); var token = await users.GeneratePasswordResetTokenAsync(u);
        Check(await users.ResetPasswordAsync(u, token, password));
    }
}
