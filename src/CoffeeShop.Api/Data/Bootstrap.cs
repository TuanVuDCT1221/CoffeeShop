using CoffeeShop.Api.Models;
using CoffeeShop.Api.Services;
using Microsoft.AspNetCore.Identity;

namespace CoffeeShop.Api.Data;

public static class Bootstrap
{
    public static async Task CreateAdmin(IServiceProvider services, IConfiguration config)
    {
        var db = services.GetRequiredService<AppDbContext>();
        var users = services.GetRequiredService<UserManager<ApplicationUser>>();
        var roles = services.GetRequiredService<RoleManager<IdentityRole>>();
        var password = config["Bootstrap:AdminPassword"];
        if (string.IsNullOrWhiteSpace(password)) throw new InvalidOperationException("Cần cấu hình Bootstrap:AdminPassword trước khi seed.");
        await using var tx = await db.Database.BeginTransactionAsync();
        foreach (var role in Permissions.AllRoles)
            if (!await roles.RoleExistsAsync(role)) AuthService.Check(await roles.CreateAsync(new IdentityRole(role)));
        if ((await users.GetUsersInRoleAsync("Admin")).Any(x => x.IsActive))
        { Console.WriteLine("Đã có Admin hoạt động. Không thay đổi tài khoản hiện có."); return; }
        var name = config["Bootstrap:AdminUserName"] ?? "admin";
        if (await users.FindByNameAsync(name) is not null) throw new InvalidOperationException("Tên Admin đã tồn tại; không tự đổi quyền hoặc mật khẩu.");
        var admin = new ApplicationUser { UserName = name, FullName = "Quản lý quán" };
        AuthService.Check(await users.CreateAsync(admin, password));
        AuthService.Check(await users.AddToRoleAsync(admin, "Admin"));
        await tx.CommitAsync();
        Console.WriteLine("Đã tạo Admin. Mật khẩu lấy từ cấu hình Bootstrap cục bộ.");
    }
}
