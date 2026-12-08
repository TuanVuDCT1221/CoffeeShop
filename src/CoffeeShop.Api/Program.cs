using System.Security.Claims;
using System.Text;
using CoffeeShop.Api.Data;
using CoffeeShop.Api.Models;
using CoffeeShop.Api.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using MySqlConnector;

var builder = WebApplication.CreateBuilder(args);
builder.Configuration.AddJsonFile("appsettings.Local.json", optional: true, reloadOnChange: false);
if (builder.Environment.IsDevelopment()) builder.Configuration.AddUserSecrets<Program>(optional: true);
builder.Configuration.AddEnvironmentVariables();
builder.Services.AddControllers();
builder.Services.AddProblemDetails();
builder.Services.AddSingleton(TimeProvider.System);
builder.Services.AddDbContext<AppDbContext>(o => o.UseMySql(
    builder.Configuration.GetConnectionString("CoffeeShop") ?? "Server=127.0.0.1;Database=coffee_shop;User ID=root;",
    new MySqlServerVersion(new Version(8, 0, 13))));
builder.Services.AddIdentityCore<ApplicationUser>(o => {
    o.Password.RequiredLength = 8; o.Password.RequireDigit = true;
    o.Password.RequireLowercase = false; o.Password.RequireUppercase = false; o.Password.RequireNonAlphanumeric = false;
    o.Lockout.MaxFailedAccessAttempts = 5; o.Lockout.DefaultLockoutTimeSpan = TimeSpan.FromMinutes(5);
}).AddRoles<IdentityRole>().AddEntityFrameworkStores<AppDbContext>().AddDefaultTokenProviders();
var key = builder.Configuration["Jwt:Key"];
if (string.IsNullOrWhiteSpace(key) || Encoding.UTF8.GetByteCount(key) < 32)
    throw new InvalidOperationException("Cấu hình Jwt:Key tối thiểu 32 byte qua User Secrets hoặc appsettings.Local.json.");
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme).AddJwtBearer(o => {
    o.TokenValidationParameters = new TokenValidationParameters {
        ValidateIssuer = true, ValidIssuer = builder.Configuration["Jwt:Issuer"],
        ValidateAudience = true, ValidAudience = builder.Configuration["Jwt:Audience"],
        ValidateIssuerSigningKey = true, IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"]!)),
        ValidateLifetime = true, ClockSkew = TimeSpan.FromSeconds(10)
    };
    o.Events = new JwtBearerEvents {
        OnTokenValidated = async context => {
            var manager = context.HttpContext.RequestServices.GetRequiredService<UserManager<ApplicationUser>>();
            var id = context.Principal?.FindFirstValue(ClaimTypes.NameIdentifier);
            var u = id is null ? null : await manager.FindByIdAsync(id);
            if (u is null || !u.IsActive || await manager.IsLockedOutAsync(u) || u.SecurityStamp != context.Principal?.FindFirstValue("stamp"))
                context.Fail("Tài khoản hoặc phiên đăng nhập không còn hợp lệ.");
        },
        OnChallenge = async context => {
            context.HandleResponse(); context.Response.Headers.WWWAuthenticate = "Bearer";
            await Results.Problem(statusCode: 401, title: "Cần đăng nhập lại.", extensions: new Dictionary<string, object?> { ["code"] = "UNAUTHORIZED" }).ExecuteAsync(context.HttpContext);
        },
        OnForbidden = context => Results.Problem(statusCode: 403, title: "Bạn không có quyền thực hiện thao tác này.",
            extensions: new Dictionary<string, object?> { ["code"] = "FORBIDDEN" }).ExecuteAsync(context.HttpContext)
    };
});
builder.Services.AddAuthorization(o => {
    o.AddPolicy("Operate", p => p.RequireRole(Permissions.AllRoles));
    o.AddPolicy("Serve", p => p.RequireRole(Permissions.ServeRoles));
    o.AddPolicy("Prepare", p => p.RequireRole(Permissions.PrepareRoles));
    o.AddPolicy("Cashier", p => p.RequireRole(Permissions.CashRoles));
    o.AddPolicy("RequestCancellation",p=>p.RequireRole("Admin","Staff","Server","Cashier"));
});
builder.Services.AddScoped<AuthService>(); builder.Services.AddScoped<CatalogService>(); builder.Services.AddScoped<OrderService>();
builder.Services.AddScoped<ShiftService>(); builder.Services.AddScoped<InventoryService>();
builder.Services.AddScoped<ReportService>(); builder.Services.AddScoped<OperationSettingsService>();
builder.Services.AddScoped<CancellationService>();
builder.Services.AddScoped<ProductImageService>();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(o => {
    o.SwaggerDoc("v1", new OpenApiInfo { Title = "CoffeeShop API", Version = "v1", Description = "API đồ án quản lý quán cà phê. Ghi đơn yêu cầu expectedOrderVersion mới nhất." });
    o.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme { Type = SecuritySchemeType.Http, Scheme = "bearer", BearerFormat = "JWT" });
    o.AddSecurityRequirement(new OpenApiSecurityRequirement { [new OpenApiSecurityScheme { Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "Bearer" } }] = Array.Empty<string>() });
});
var app = builder.Build();
app.Use(async (context, next) => {
    try { await next(context); }
    catch (Exception ex) when (!context.Response.HasStarted) {
        if (ex is OperationCanceledException && context.RequestAborted.IsCancellationRequested) return;
        var mysql = ex as MySqlException ?? ex.InnerException as MySqlException;
        var (status, code, message) = ex switch {
            BusinessException b => (b.Status, b.Code, b.Message),
            DbUpdateConcurrencyException => (409, "STALE_ORDER", "Dữ liệu đã thay đổi. Hãy tải lại."),
            _ when mysql?.Number is 1062 or 1213 or 1205 => (409, "DATA_CONFLICT", "Dữ liệu bị trùng hoặc đang được xử lý. Hãy tải lại và thử lại."),
            _ when mysql?.Number is 1451 or 1452 or 3819 or 1644 => (400, "DATA_CONSTRAINT", "Dữ liệu không thỏa ràng buộc hệ thống."),
            _ when mysql is not null => (503, "DATABASE_UNAVAILABLE", "Không thể xử lý cơ sở dữ liệu. Kiểm tra cấu hình kết nối."),
            _ => (500, "INTERNAL_ERROR", "Có lỗi khi xử lý yêu cầu.")
        };
        if (status >= 500) app.Logger.LogError(ex, "Request failed: {TraceId}", context.TraceIdentifier);
        context.Response.Clear();
        await Results.Problem(statusCode: status, title: message, extensions: new Dictionary<string, object?> {
            ["code"] = code, ["traceId"] = context.TraceIdentifier }).ExecuteAsync(context);
    }
});
if (app.Environment.IsDevelopment()) { app.UseSwagger(); app.UseSwaggerUI(); }
if (!app.Environment.IsDevelopment()) app.UseHttpsRedirection();
app.UseDefaultFiles();
app.UseStaticFiles(new StaticFileOptions {
    OnPrepareResponse = context => {
        var extension = Path.GetExtension(context.File.Name);
        if (extension is ".html" or ".js" or ".css")
            context.Context.Response.Headers.CacheControl = "no-cache";
    }
});
app.UseAuthentication(); app.UseAuthorization();
app.MapGet("/health/live", () => Results.Ok(new { status = "ok" })).AllowAnonymous();
app.MapControllers();
if (args.Contains("--upgrade-database"))
{
    await SchemaUpgrade.Apply(app.Configuration.GetConnectionString("CoffeeShop")!);
    return;
}
if (args.Contains("--seed-demo-data"))
{
    await using var scope = app.Services.CreateAsyncScope();
    var users = scope.ServiceProvider.GetRequiredService<UserManager<ApplicationUser>>();
    var admin = (await users.GetUsersInRoleAsync("Admin")).FirstOrDefault(u => u.IsActive)
        ?? throw new InvalidOperationException("Cần tạo tài khoản quản lý trước khi nhập dữ liệu mẫu.");
    await DemoData.Apply(scope.ServiceProvider.GetRequiredService<AppDbContext>(), admin.Id);
    return;
}
if(args.Contains("--seed-demo-accounts"))
{
    await using var scope=app.Services.CreateAsyncScope();await DemoAccounts.Apply(scope.ServiceProvider);return;
}
if (args.Contains("--seed-admin"))
{
    await using var scope = app.Services.CreateAsyncScope();
    await Bootstrap.CreateAdmin(scope.ServiceProvider, app.Configuration);
    return;
}
await app.RunAsync();

public partial class Program { }
