using CoffeeShop.Api.Models;
using CoffeeShop.Api.Services;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace CoffeeShop.Api.Data;
public static class DemoAccounts
{
    // Public classroom accounts, only for constructing a fresh demo database.
    public static async Task Apply(IServiceProvider services)
    {
        var db=services.GetRequiredService<AppDbContext>();
        if(await db.Users.AnyAsync())throw new InvalidOperationException("Chỉ tạo tài khoản demo trên database chưa có người dùng.");
        var users=services.GetRequiredService<UserManager<ApplicationUser>>();
        var roles=services.GetRequiredService<RoleManager<IdentityRole>>();
        await using var tx=await db.Database.BeginTransactionAsync();
        foreach(var role in Permissions.AllRoles)
            if(!await roles.RoleExistsAsync(role))AuthService.Check(await roles.CreateAsync(new IdentityRole(role)));
        foreach(var (name,password,role,fullName) in new[]{
            ("admin","Admin123456!","Admin","Quản lý quán"),
            ("cashier","Cashier123!","Cashier","Thu ngân"),
            ("server","Server123!","Server","Phục vụ"),
            ("barista","Barista123!","Barista","Nhân viên pha chế"),
            ("staff","Staff123456!","Staff","Nhân viên")})
        {
            var user=new ApplicationUser{UserName=name,FullName=fullName};
            AuthService.Check(await users.CreateAsync(user,password));AuthService.Check(await users.AddToRoleAsync(user,role));
        }
        await tx.CommitAsync();Console.WriteLine("Đã tạo 5 tài khoản demo của dự án.");
    }
}
