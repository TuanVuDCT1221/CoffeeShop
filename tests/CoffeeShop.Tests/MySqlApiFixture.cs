using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using CoffeeShop.Api.Data;
using CoffeeShop.Api.Models;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using MySqlConnector;

namespace CoffeeShop.Tests;

public sealed class MySqlApiFixture : IAsyncLifetime
{
    public const string Password = "TestCoffee123!";
    public WebApplicationFactory<Program> App { get; private set; } = null!;
    public string ConnectionString { get; private set; } = "";
    private readonly string database = "coffee_shop_test_" + Guid.NewGuid().ToString("N");
    private string serverConnection = "";
    private bool created;
    public async Task InitializeAsync()
    {
        var directory = new DirectoryInfo(AppContext.BaseDirectory);
        while (directory is not null && !File.Exists(Path.Combine(directory.FullName, "CoffeeShop.sln"))) directory = directory.Parent;
        var root = directory?.FullName ?? throw new InvalidOperationException("Không tìm thấy thư mục solution.");
        var localPath = Path.Combine(root, "src/CoffeeShop.Api/appsettings.Local.json");
        var config = new ConfigurationBuilder().AddJsonFile(localPath, optional: true).Build();
        var source = Environment.GetEnvironmentVariable("COFFEESHOP_TEST_CONNECTION") ?? config.GetConnectionString("CoffeeShop")
            ?? throw new InvalidOperationException("Cần cấu hình MySQL trước khi chạy integration tests. Xem README.");
        var cs = new MySqlConnectionStringBuilder(source) { Database = "", DateTimeKind = MySqlDateTimeKind.Utc };
        serverConnection = cs.ConnectionString;
        await using (var connection = new MySqlConnection(serverConnection))
        {
            await connection.OpenAsync();
            var sql = await File.ReadAllTextAsync(Path.Combine(root, "database/01_create_coffee_shop.sql"));
            // Generated identifier contains only the fixed prefix and a hexadecimal GUID.
            sql = sql.Replace("coffee_shop", database, StringComparison.Ordinal);
            await using var command = new MySqlCommand(sql, connection);
            created = true; // Dispose removes only the generated test database, including partial setup.
            await command.ExecuteNonQueryAsync();
            var validation = await File.ReadAllTextAsync(Path.Combine(root, "database/02_mysql_8_0_13_validation.sql"));
            validation = validation.Replace("coffee_shop", database, StringComparison.Ordinal)
                .Replace("DELIMITER $$", "", StringComparison.Ordinal).Replace("DELIMITER ;", "", StringComparison.Ordinal);
            foreach (var statement in validation.Split("$$", StringSplitOptions.RemoveEmptyEntries))
            {
                if (string.IsNullOrWhiteSpace(statement)) continue;
                await using var trigger = new MySqlCommand(statement, connection);
                await trigger.ExecuteNonQueryAsync();
            }
            await SchemaUpgrade.Execute(connection,await File.ReadAllTextAsync(Path.Combine(root,"database/03_registered_features.sql")));
            await SchemaUpgrade.Execute(connection,await File.ReadAllTextAsync(Path.Combine(root,"database/04_order_changes.sql")));
            await SchemaUpgrade.Execute(connection,await File.ReadAllTextAsync(Path.Combine(root,"database/05_kitchen_cancellations_images.sql")));
            await SchemaUpgrade.Execute(connection,await File.ReadAllTextAsync(Path.Combine(root,"database/06_remove_legacy_cancellation_codes.sql")));
        }
        cs.Database = database; ConnectionString = cs.ConnectionString;
        var webRoot=Path.Combine(root,"tmp",database,"wwwroot"); Directory.CreateDirectory(webRoot);
        App = new WebApplicationFactory<Program>().WithWebHostBuilder(builder => {
            builder.UseWebRoot(webRoot);
            builder.UseEnvironment("Development");
            builder.ConfigureAppConfiguration((_, c) => c.AddInMemoryCollection(new Dictionary<string, string?> {
                ["Jwt:Key"] = new string('t', 64), ["Jwt:Issuer"] = "CoffeeShop.Api", ["Jwt:Audience"] = "CoffeeShop.Web",
                ["Logging:LogLevel:Default"] = "Warning", ["Logging:LogLevel:Microsoft"] = "Warning"
            }));
            builder.ConfigureServices(services => {
                services.RemoveAll<DbContextOptions<AppDbContext>>();
                services.AddDbContext<AppDbContext>(o => o.UseMySql(ConnectionString, new MySqlServerVersion(new Version(8,0,13))));
            });
        });
        await using var scope = App.Services.CreateAsyncScope();
        var users = scope.ServiceProvider.GetRequiredService<UserManager<ApplicationUser>>();
        foreach (var (name, role) in new[] { ("admin.test", "Admin"), ("staff.test", "Staff"), ("other.test", "Staff"), ("cashier.test","Cashier"), ("server.test","Server"), ("barista.test","Barista") })
        {
            var user = new ApplicationUser { UserName = name, FullName = name };
            var result = await users.CreateAsync(user, Password);
            if (!result.Succeeded) throw new InvalidOperationException(string.Join(';', result.Errors.Select(x => x.Description)));
            result = await users.AddToRoleAsync(user, role);
            if (!result.Succeeded) throw new InvalidOperationException("Không tạo được vai trò test.");
            if (role is "Admin" or "Staff" or "Cashier")
            {
                var context=scope.ServiceProvider.GetRequiredService<AppDbContext>();
                context.CashShifts.Add(new CashShift {Code="TEST"+Guid.NewGuid().ToString("N")[..20],UserId=user.Id,OpenedAt=DateTime.UtcNow,OpeningCash=0});
                await context.SaveChangesAsync();
            }
        }
        await DemoData.Apply(scope.ServiceProvider.GetRequiredService<AppDbContext>(), (await users.FindByNameAsync("admin.test"))!.Id);
    }
    public async Task<HttpClient> Client(string name)
    {
        var client = App.CreateClient();
        var response = await client.PostAsJsonAsync("/api/auth/login", new { userName = name, password = Password });
        response.EnsureSuccessStatusCode();
        var data = await response.Content.ReadFromJsonAsync<JsonElement>();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", data.GetProperty("accessToken").GetString());
        return client;
    }
    public async Task DisposeAsync()
    {
        if (App is not null) await App.DisposeAsync();
        if (created && database.StartsWith("coffee_shop_test_", StringComparison.Ordinal) && database.Length == 49)
        {
            MySqlConnection.ClearAllPools();
            await using var c = new MySqlConnection(serverConnection); await c.OpenAsync();
            await using var cmd = new MySqlCommand($"DROP DATABASE IF EXISTS `{database}`", c); await cmd.ExecuteNonQueryAsync();
        }
    }
}
