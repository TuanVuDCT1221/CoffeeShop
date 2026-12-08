using System.Net;
using System.Net.Http.Json;
using CoffeeShop.Api.DTOs;
using MySqlConnector;

namespace CoffeeShop.Tests;

public partial class MySqlApiTests(MySqlApiFixture fixture) : IClassFixture<MySqlApiFixture>
{
    private static async Task<OrderDto> Order(HttpResponseMessage response)
    {
        Assert.True(response.IsSuccessStatusCode, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<OrderDto>())!;
    }
    private async Task<OrderDto> NewOrder(HttpClient staff) => await Order(await staff.PostAsJsonAsync("/api/orders", new { orderType = "Takeaway" }));
    private async Task<OrderDto> SubmitAndDeliver(HttpClient client,OrderDto order)
    {
        order=await Order(await client.PostAsJsonAsync($"/api/orders/{order.Id}/submit",new {expectedOrderVersion=order.Version}));
        using var kitchen=await fixture.Client("barista.test");
        foreach(var item in order.Items.Where(i=>i.PreparationStatus=="Pending").ToList())
        foreach(var status in new[]{"Preparing","Done","Delivered"})
            order=await Order(await (status=="Delivered"?client:kitchen).PutAsJsonAsync($"/api/orders/{order.Id}/items/{item.Id}/preparation",new {expectedOrderVersion=order.Version,status}));
        return order;
    }
    private async Task<OrderDto> ReadyOrder(HttpClient staff)
    {
        var o = await NewOrder(staff);
        o = await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items", new { productId = 2, quantity = 2, expectedOrderVersion = o.Version }));
        return await SubmitAndDeliver(staff,o);
    }
    [Fact] public async Task AuthenticationAndRoleGuards()
    {
        using var anonymous = fixture.App.CreateClient();
        Assert.Equal(HttpStatusCode.Unauthorized, (await anonymous.GetAsync("/api/tables")).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await anonymous.PostAsJsonAsync("/api/auth/login", new { userName = "admin.test", password = "wrong" })).StatusCode);
        using var staff = await fixture.Client("staff.test");
        Assert.Equal(HttpStatusCode.Forbidden, (await staff.GetAsync("/api/users")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await staff.PostAsJsonAsync("/api/products", new { categoryId = 1, name = "X", price = 1 })).StatusCode);
    }
    [Fact] public async Task FullSalePreservesPriceAndPaysExactlyOnce()
    {
        using var admin = await fixture.Client("admin.test"); using var staff = await fixture.Client("staff.test");
        var productResponse = await admin.PostAsJsonAsync("/api/products", new { categoryId = 1, name = "Món kiểm thử giá", price = 30000 });
        productResponse.EnsureSuccessStatusCode();
        var p = await productResponse.Content.ReadFromJsonAsync<CoffeeShop.Api.Models.Product>();
        await AddSimpleRecipe(admin, p!.Id);
        var o = await NewOrder(staff);
        o = await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items", new { productId = p!.Id, quantity = 2, expectedOrderVersion = o.Version }));
        (await admin.PutAsJsonAsync($"/api/products/{p!.Id}", new { categoryId = 1, name = "Tên mới", price = 32000 })).EnsureSuccessStatusCode();
        var detail = await staff.GetFromJsonAsync<OrderDto>($"/api/orders/{o.Id}");
        Assert.Equal(60000, detail!.Total); Assert.Equal("Món kiểm thử giá", detail.Items[0].Name);
        Assert.Equal(HttpStatusCode.BadRequest, (await staff.PostAsJsonAsync($"/api/orders/{o.Id}/payment", new { method = "Cash", cashReceived = 100000, expectedOrderVersion = o.Version })).StatusCode);
        o = await SubmitAndDeliver(staff,o);
        Assert.Equal(HttpStatusCode.BadRequest, (await staff.PostAsJsonAsync($"/api/orders/{o.Id}/payment", new { method = "Cash", cashReceived = 50000, expectedOrderVersion = o.Version })).StatusCode);
        var readyVersion = o.Version;
        o = await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/payment", new { method = "Cash", cashReceived = 100000, expectedOrderVersion = readyVersion }));
        Assert.Equal("Paid", o.Status); Assert.Equal(40000, o.Payment!.ChangeAmount);
        Assert.Equal(HttpStatusCode.Conflict, (await staff.PostAsJsonAsync($"/api/orders/{o.Id}/payment", new { method = "Cash", cashReceived = 100000, expectedOrderVersion = readyVersion })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await staff.GetAsync($"/api/orders/{o.Id}/receipt")).StatusCode);
        using var other = await fixture.Client("other.test");
        Assert.Equal(HttpStatusCode.Forbidden, (await other.GetAsync($"/api/orders/{o.Id}")).StatusCode);
    }
    [Fact] public async Task ConcurrentPaymentsHaveOnlyOneWinner()
    {
        using var staff = await fixture.Client("staff.test"); var o = await ReadyOrder(staff);
        var responses = await Task.WhenAll(Enumerable.Range(0, 2).Select(_ => staff.PostAsJsonAsync($"/api/orders/{o.Id}/payment", new { method = "BankTransfer", expectedOrderVersion = o.Version })));
        Assert.Single(responses, x => x.StatusCode == HttpStatusCode.OK);
        Assert.Single(responses, x => x.StatusCode == HttpStatusCode.Conflict);
        await using var db = new MySqlConnection(fixture.ConnectionString); await db.OpenAsync();
        await using var cmd = new MySqlCommand("SELECT COUNT(*) FROM Payments WHERE OrderId=@id", db); cmd.Parameters.AddWithValue("id", o.Id);
        Assert.Equal(1L, Convert.ToInt64(await cmd.ExecuteScalarAsync()));
    }
    [Fact] public async Task TableOccupationTransferCancellationAndInvalidItems()
    {
        using var admin = await fixture.Client("admin.test"); using var staff = await fixture.Client("staff.test");
        var tableResponse = await admin.PostAsJsonAsync("/api/tables", new { code = "T" + Guid.NewGuid().ToString("N")[..10], name = "Bàn test" });
        tableResponse.EnsureSuccessStatusCode();
        var t = (await tableResponse.Content.ReadFromJsonAsync<CoffeeShop.Api.Models.CafeTable>())!;
        var responses = await Task.WhenAll(Enumerable.Range(0, 2).Select(_ => staff.PostAsJsonAsync("/api/orders", new { orderType = "DineIn", tableId = t.Id })));
        var o = await Order(Assert.Single(responses, x => x.StatusCode == HttpStatusCode.Created));
        Assert.Single(responses, x => x.StatusCode == HttpStatusCode.Conflict);
        Assert.Equal(HttpStatusCode.BadRequest, (await admin.PutAsJsonAsync($"/api/tables/{t.Id}/active", new { isActive = false })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items", new { productId = 2, quantity = 0, expectedOrderVersion = o.Version })).StatusCode);
        o = await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items", new { productId = 2, quantity = 1, expectedOrderVersion = o.Version }));
        Assert.Equal(HttpStatusCode.Conflict, (await staff.PutAsJsonAsync($"/api/orders/{o.Id}/items/{o.Items[0].Id}", new { quantity = 2, expectedOrderVersion = o.Version - 1 })).StatusCode);
        o = await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/transfer", new { tableId = 9, expectedOrderVersion = o.Version }));
        Assert.Equal(9, o.TableId);
        Assert.Equal(HttpStatusCode.Forbidden, (await staff.PostAsJsonAsync($"/api/orders/{o.Id}/cancel", new { reason = "Khách đổi ý", expectedOrderVersion = o.Version })).StatusCode);
        o = await ApprovedCancellation(staff,admin,o,[],true);
        Assert.Equal("Cancelled", o.Status);
        Assert.Equal(HttpStatusCode.Conflict, (await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items", new { productId = 2, quantity = 1, expectedOrderVersion = o.Version })).StatusCode);
        Assert.DoesNotContain((await admin.GetFromJsonAsync<List<System.Text.Json.JsonElement>>("/api/preparation/items"))!, x => x.GetProperty("orderId").GetInt32() == o.Id);
    }
    [Fact] public async Task LockingStaffInvalidatesExistingToken()
    {
        using var admin = await fixture.Client("admin.test");
        var username = "lock." + Guid.NewGuid().ToString("N")[..10];
        var created = await admin.PostAsJsonAsync("/api/users", new { userName = username, fullName = "Khóa test", password = MySqlApiFixture.Password });
        created.EnsureSuccessStatusCode();
        var user = await created.Content.ReadFromJsonAsync<System.Text.Json.JsonElement>();
        using var staff = await fixture.Client(username);
        (await admin.PutAsJsonAsync($"/api/users/{user.GetProperty("id").GetString()}/active", new { isActive = false })).EnsureSuccessStatusCode();
        Assert.Equal(HttpStatusCode.Unauthorized, (await staff.GetAsync("/api/auth/me")).StatusCode);
    }

    [Fact] public async Task PendingEditsRollbackAndCompletedItemsAreProtected()
    {
        using var admin = await fixture.Client("admin.test");
        using var staff = await fixture.Client("staff.test");
        var o = await NewOrder(staff);
        Assert.Equal(HttpStatusCode.BadRequest, (await staff.PostAsJsonAsync($"/api/orders/{o.Id}/payment", new { method = "BankTransfer", expectedOrderVersion = o.Version })).StatusCode);
        o = await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items", new { productId = 2, quantity = 1, expectedOrderVersion = o.Version }));
        Assert.Equal(HttpStatusCode.NotFound, (await staff.PutAsJsonAsync($"/api/orders/{o.Id}/items/2147483647", new { quantity = 2, expectedOrderVersion = o.Version })).StatusCode);
        // Failed transaction must not consume the version.
        o = await Order(await staff.PutAsJsonAsync($"/api/orders/{o.Id}/items/{o.Items[0].Id}", new { quantity = 3, note = "Ít đá", expectedOrderVersion = o.Version }));
        Assert.Equal(90000, o.Total);
        var removedId = o.Items[0].Id;
        Assert.Equal(HttpStatusCode.Gone, (await staff.DeleteAsync($"/api/orders/{o.Id}/items/{removedId}?expectedOrderVersion={o.Version}")).StatusCode);
        o=await ApprovedCancellation(staff,admin,o,[removedId]);
        o = (await staff.GetFromJsonAsync<OrderDto>($"/api/orders/{o.Id}"))!;
        Assert.Equal("Cancelled", Assert.Single(o.Items).PreparationStatus);
        o = await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items", new { productId = 2, quantity = 1, expectedOrderVersion = o.Version }));
        o = await SubmitAndDeliver(staff,o);
        Assert.Equal(HttpStatusCode.BadRequest, (await staff.PutAsJsonAsync($"/api/orders/{o.Id}/items/{o.Items[0].Id}", new { quantity = 2, expectedOrderVersion = o.Version })).StatusCode);
        Assert.Equal(HttpStatusCode.Gone, (await staff.DeleteAsync($"/api/orders/{o.Id}/items/{o.Items[0].Id}?expectedOrderVersion={o.Version}")).StatusCode);
    }

    [Fact] public async Task CatalogAvailabilityAndDatabaseChecksAreEnforced()
    {
        using var admin = await fixture.Client("admin.test"); using var staff = await fixture.Client("staff.test");
        var categoryResponse = await admin.PostAsJsonAsync("/api/categories", new { name = "Danh mục test" });
        categoryResponse.EnsureSuccessStatusCode();
        var category = (await categoryResponse.Content.ReadFromJsonAsync<CoffeeShop.Api.Models.Category>())!;
        var productResponse = await admin.PostAsJsonAsync("/api/products", new { categoryId = category.Id, name = "Món test", price = 10000 });
        productResponse.EnsureSuccessStatusCode();
        var product = (await productResponse.Content.ReadFromJsonAsync<CoffeeShop.Api.Models.Product>())!;
        Assert.Equal(HttpStatusCode.BadRequest, (await admin.PutAsJsonAsync($"/api/categories/{category.Id}/active", new { isActive = false })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await admin.PutAsJsonAsync($"/api/products/{product.Id}", new { categoryId = category.Id, name = "Giá lẻ", price = 10000.5 })).StatusCode);
        (await admin.PutAsJsonAsync($"/api/products/{product.Id}/availability", new { isAvailable = false })).EnsureSuccessStatusCode();
        var o = await NewOrder(staff);
        Assert.Equal(HttpStatusCode.BadRequest, (await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items", new { productId = product.Id, quantity = 1, expectedOrderVersion = o.Version })).StatusCode);
        (await admin.PutAsJsonAsync($"/api/products/{product.Id}/availability", new { isAvailable = true })).EnsureSuccessStatusCode();
        o = await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items", new { productId = product.Id, quantity = 1, expectedOrderVersion = o.Version }));
        (await admin.PutAsJsonAsync($"/api/products/{product.Id}/active", new { isActive = false })).EnsureSuccessStatusCode();
        (await admin.PutAsJsonAsync($"/api/categories/{category.Id}/active", new { isActive = false })).EnsureSuccessStatusCode();
        Assert.Equal(10000, (await staff.GetFromJsonAsync<OrderDto>($"/api/orders/{o.Id}"))!.Total);
        await using var connection = new MySqlConnection(fixture.ConnectionString); await connection.OpenAsync();
        await using var command = new MySqlCommand("INSERT INTO Products(CategoryId,Name,Price) VALUES(@category,'invalid',0)", connection);
        command.Parameters.AddWithValue("category", category.Id);
        var ex = await Assert.ThrowsAsync<MySqlException>(() => command.ExecuteNonQueryAsync());
        Assert.Contains(ex.Number, new[] { 1644, 3819 }); // Trigger on 8.0.13, CHECK on newer MySQL.
    }
}
