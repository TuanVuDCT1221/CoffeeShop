using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
namespace CoffeeShop.Tests;

public partial class MySqlApiTests
{
    private static async Task AddSimpleRecipe(HttpClient admin, int productId)
    {
        var ingredient = (await (await admin.PostAsJsonAsync("/api/inventory/ingredients", new { name = "Thành phẩm test " + productId, unit = "cái", reorderLevel = 1 })).Content.ReadFromJsonAsync<Ingredient>())!;
        var receipt = await Json(await admin.PostAsJsonAsync("/api/inventory/receipts", new { items = new[] { new { ingredientId = ingredient.Id, quantity = 100 } } }));
        await Json(await admin.PostAsJsonAsync($"/api/inventory/receipts/{receipt.GetProperty("id").GetInt32()}/confirm", new { expectedVersion = 1 }));
        await Json(await admin.PutAsJsonAsync($"/api/inventory/recipes/{productId}", new { items = new[] { new { ingredientId = ingredient.Id, quantity = 1 } } }));
    }
    private static async Task<JsonElement> Json(HttpResponseMessage response)
    {
        Assert.True(response.IsSuccessStatusCode,await response.Content.ReadAsStringAsync());
        return await response.Content.ReadFromJsonAsync<JsonElement>();
    }
    [Fact] public async Task RecipeIsRequiredEvenForAddonsAndConcurrentSalesCannotOversell()
    {
        using var admin = await fixture.Client("admin.test"); using var staff = await fixture.Client("staff.test");
        var product = (await (await admin.PostAsJsonAsync("/api/products", new { categoryId = 1, name = "Món thêm cần tồn " + Guid.NewGuid().ToString("N")[..8], price = 5000, requiresPreparation = false })).Content.ReadFromJsonAsync<Product>())!;
        var a = await NewOrder(staff);
        a = await Order(await staff.PostAsJsonAsync($"/api/orders/{a.Id}/items", new { productId = product.Id, quantity = 6, expectedOrderVersion = a.Version }));
        var missing = await staff.PostAsJsonAsync($"/api/orders/{a.Id}/submit", new { expectedOrderVersion = a.Version });
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode); Assert.Contains("RECIPE_REQUIRED", await missing.Content.ReadAsStringAsync());
        var ingredient = (await (await admin.PostAsJsonAsync("/api/inventory/ingredients", new { name = "Tồn giới hạn " + product.Id, unit = "g", reorderLevel = 1 })).Content.ReadFromJsonAsync<Ingredient>())!;
        var receipt = await Json(await admin.PostAsJsonAsync("/api/inventory/receipts", new { items = new[] { new { ingredientId = ingredient.Id, quantity = 5 } } }));
        await Json(await admin.PostAsJsonAsync($"/api/inventory/receipts/{receipt.GetProperty("id").GetInt32()}/confirm", new { expectedVersion = 1 }));
        await Json(await admin.PutAsJsonAsync($"/api/inventory/recipes/{product.Id}", new { items = new[] { new { ingredientId = ingredient.Id, quantity = 1 } } }));
        var insufficient = await staff.PostAsJsonAsync($"/api/orders/{a.Id}/submit", new { expectedOrderVersion = a.Version });
        Assert.Equal(HttpStatusCode.BadRequest, insufficient.StatusCode); Assert.Contains("INSUFFICIENT_STOCK", await insufficient.Content.ReadAsStringAsync());
        Assert.Equal(5, (await admin.GetFromJsonAsync<List<Ingredient>>("/api/inventory/ingredients"))!.Single(i => i.Id == ingredient.Id).StockQuantity);
        Assert.Equal(a.Version, (await staff.GetFromJsonAsync<OrderDto>($"/api/orders/{a.Id}"))!.Version);
        a = await Order(await staff.PutAsJsonAsync($"/api/orders/{a.Id}/items/{a.Items[0].Id}", new { quantity = 3, expectedOrderVersion = a.Version }));
        var b = await NewOrder(staff);
        b = await Order(await staff.PostAsJsonAsync($"/api/orders/{b.Id}/items", new { productId = product.Id, quantity = 3, expectedOrderVersion = b.Version }));
        var results = await Task.WhenAll(new[] { a, b }.Select(o => staff.PostAsJsonAsync($"/api/orders/{o.Id}/submit", new { expectedOrderVersion = o.Version })));
        Assert.Single(results, r => r.StatusCode == HttpStatusCode.OK); Assert.Single(results, r => r.StatusCode == HttpStatusCode.BadRequest);
        Assert.Equal(2, (await admin.GetFromJsonAsync<List<Ingredient>>("/api/inventory/ingredients"))!.Single(i => i.Id == ingredient.Id).StockQuantity);
        var page = await admin.GetFromJsonAsync<PageResult<Product>>($"/api/products?search={Uri.EscapeDataString(product.Name)}");
        Assert.True(page!.Items.Single().HasRecipe); Assert.True(page.Items.Single().CanSell); Assert.Equal(2, page.Items.Single().MaxServings);
        await Json(await admin.PutAsJsonAsync($"/api/inventory/recipes/{product.Id}", new { items = Array.Empty<object>() }));
        page = await admin.GetFromJsonAsync<PageResult<Product>>($"/api/products?search={Uri.EscapeDataString(product.Name)}");
        Assert.False(page!.Items.Single().CanSell); Assert.Equal("Chưa có công thức", page.Items.Single().StockIssue);
    }
    [Fact] public async Task SpecializedRolesAreRestrictedAndRoleChangesInvalidateTokens()
    {
        using var manager=await fixture.Client("admin.test");using var server=await fixture.Client("server.test");
        using var barista=await fixture.Client("barista.test");using var cashier=await fixture.Client("cashier.test");
        Assert.Equal(HttpStatusCode.Forbidden,(await server.PostAsJsonAsync("/api/orders/999/payment",new {method="Cash",cashReceived=100,expectedOrderVersion=1})).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden,(await barista.PostAsJsonAsync("/api/orders",new {orderType="Takeaway"})).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden,(await cashier.GetAsync("/api/inventory/ingredients")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden,(await server.GetAsync("/api/reports/revenue?fromDate=2026-12-01&toDate=2026-12-08")).StatusCode);
        var name="role."+Guid.NewGuid().ToString("N")[..10];
        var u=await Json(await manager.PostAsJsonAsync("/api/users",new {userName=name,fullName="Nhân viên vai trò",password=MySqlApiFixture.Password,role="Server"}));
        using var old=await fixture.Client(name);
        (await manager.PutAsJsonAsync("/api/users/"+u.GetProperty("id").GetString(),new {fullName="Thu ngân mới",role="Cashier"})).EnsureSuccessStatusCode();
        Assert.Equal(HttpStatusCode.Unauthorized,(await old.GetAsync("/api/auth/me")).StatusCode);
        using var fresh=await fixture.Client(name);
        Assert.Equal(HttpStatusCode.NoContent,(await fresh.GetAsync("/api/shifts/current")).StatusCode);
        Assert.Equal(HttpStatusCode.Created,(await fresh.PostAsJsonAsync("/api/orders",new {orderType="Takeaway"})).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest,(await manager.PutAsJsonAsync("/api/users/"+u.GetProperty("id").GetString(),new {fullName="Không nâng quyền",role="Admin"})).StatusCode);
    }
    [Fact] public async Task ReceiptConfirmationAndSubmissionDeductStockExactlyOnce()
    {
        using var admin=await fixture.Client("admin.test");using var staff=await fixture.Client("staff.test");
        var ingredient=(await (await admin.PostAsJsonAsync("/api/inventory/ingredients",new {name="Nguyên liệu "+Guid.NewGuid().ToString("N")[..8],unit="g",reorderLevel=1})).Content.ReadFromJsonAsync<Ingredient>())!;
        var receipt=await Json(await admin.PostAsJsonAsync("/api/inventory/receipts",new {items=new[]{new {ingredientId=ingredient.Id,quantity=10,unitCost=1000}}}));
        var receiptId=receipt.GetProperty("id").GetInt32();
        var confirms=await Task.WhenAll(Enumerable.Range(0,2).Select(_=>admin.PostAsJsonAsync($"/api/inventory/receipts/{receiptId}/confirm",new {expectedVersion=1})));
        Assert.Single(confirms,r=>r.StatusCode==HttpStatusCode.OK);Assert.Single(confirms,r=>r.StatusCode==HttpStatusCode.Conflict);
        var product=(await (await admin.PostAsJsonAsync("/api/products",new {categoryId=1,name="Món có công thức "+ingredient.Id,price=25000})).Content.ReadFromJsonAsync<Product>())!;
        (await admin.PutAsJsonAsync($"/api/inventory/recipes/{product.Id}",new {items=new[]{new {ingredientId=ingredient.Id,quantity=2}}})).EnsureSuccessStatusCode();
        var o=await NewOrder(staff);
        o=await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items",new {productId=product.Id,quantity=2,expectedOrderVersion=o.Version}));
        Assert.Equal("Draft",o.Items[0].PreparationStatus);
        o=await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/submit",new {expectedOrderVersion=o.Version}));
        Assert.Equal("Pending",o.Items[0].PreparationStatus);
        Assert.Equal(HttpStatusCode.BadRequest,(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/submit",new {expectedOrderVersion=o.Version})).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest,(await staff.PutAsJsonAsync($"/api/orders/{o.Id}/items/{o.Items[0].Id}",new {quantity=3,expectedOrderVersion=o.Version})).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden,(await staff.PutAsJsonAsync($"/api/orders/{o.Id}/items/{o.Items[0].Id}/preparation",new {status="Done",expectedOrderVersion=o.Version})).StatusCode);
        foreach(var status in new[]{"Preparing","Done","Delivered"})o=await Step(staff,o,o.Items[0].Id,status);
        var ingredients=await admin.GetFromJsonAsync<List<Ingredient>>("/api/inventory/ingredients");
        Assert.Equal(6,ingredients!.Single(i=>i.Id==ingredient.Id).StockQuantity);
        o=await Order(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/payment",new {method="BankTransfer",expectedOrderVersion=o.Version}));
        Assert.Equal(50000,o.Payment!.Amount);
        var tooMuch=await NewOrder(staff);
        tooMuch=await Order(await staff.PostAsJsonAsync($"/api/orders/{tooMuch.Id}/items",new {productId=product.Id,quantity=4,expectedOrderVersion=tooMuch.Version}));
        Assert.Equal(HttpStatusCode.BadRequest,(await staff.PostAsJsonAsync($"/api/orders/{tooMuch.Id}/submit",new {expectedOrderVersion=tooMuch.Version})).StatusCode);
        var unchanged=(await staff.GetFromJsonAsync<OrderDto>($"/api/orders/{tooMuch.Id}"))!;
        Assert.Equal(tooMuch.Version,unchanged.Version);Assert.Equal("Draft",unchanged.Items[0].PreparationStatus);
        Assert.Equal(6,(await admin.GetFromJsonAsync<List<Ingredient>>("/api/inventory/ingredients"))!.Single(i=>i.Id==ingredient.Id).StockQuantity);
    }
    [Fact] public async Task StocktakeRequiresReviewWhenStockChanged()
    {
        using var admin=await fixture.Client("admin.test");
        var ingredient=(await (await admin.PostAsJsonAsync("/api/inventory/ingredients",new {name="Kiểm kê test",unit="ml",reorderLevel=0})).Content.ReadFromJsonAsync<Ingredient>())!;
        async Task Receive(decimal quantity){var r=await Json(await admin.PostAsJsonAsync("/api/inventory/receipts",new {items=new[]{new {ingredientId=ingredient.Id,quantity}}}));(await admin.PostAsJsonAsync($"/api/inventory/receipts/{r.GetProperty("id").GetInt32()}/confirm",new {expectedVersion=1})).EnsureSuccessStatusCode();}
        await Receive(10);
        var stocktake=await Json(await admin.PostAsJsonAsync("/api/inventory/stocktakes",new {items=new[]{new {ingredientId=ingredient.Id,countedQuantity=8}}}));
        var id=stocktake.GetProperty("id").GetInt32();await Receive(1);
        Assert.Equal(HttpStatusCode.Conflict,(await admin.PostAsJsonAsync($"/api/inventory/stocktakes/{id}/confirm",new {expectedVersion=1})).StatusCode);
        stocktake=await Json(await admin.PostAsJsonAsync($"/api/inventory/stocktakes/{id}/refresh",new {expectedVersion=1}));
        Assert.Equal(11,stocktake.GetProperty("items")[0].GetProperty("expectedQuantity").GetDecimal());
        stocktake=await Json(await admin.PostAsJsonAsync($"/api/inventory/stocktakes/{id}/confirm",new {expectedVersion=stocktake.GetProperty("version").GetInt64()}));
        Assert.Equal("Confirmed",stocktake.GetProperty("status").GetString());
        Assert.Equal(8,(await admin.GetFromJsonAsync<List<Ingredient>>("/api/inventory/ingredients"))!.Single(i=>i.Id==ingredient.Id).StockQuantity);
        Assert.Equal(HttpStatusCode.Conflict,(await admin.PostAsJsonAsync($"/api/inventory/stocktakes/{id}/confirm",new {expectedVersion=stocktake.GetProperty("version").GetInt64()})).StatusCode);
    }
    [Fact] public async Task CashShiftCountsActualCashAndReportsGroupByMethodAndShift()
    {
        using var admin=await fixture.Client("admin.test");using var server=await fixture.Client("server.test");
        var name="cash."+Guid.NewGuid().ToString("N")[..8];
        (await admin.PostAsJsonAsync("/api/users",new {userName=name,fullName="Thu ngân ca test",password=MySqlApiFixture.Password,role="Cashier"})).EnsureSuccessStatusCode();
        using var cashier=await fixture.Client(name);
        var shift=await Json(await cashier.PostAsJsonAsync("/api/shifts",new {openingCash=100000}));var id=shift.GetProperty("id").GetInt32();
        shift=await Json(await cashier.PostAsJsonAsync($"/api/shifts/{id}/movements",new {type="In",amount=20000,reason="Bổ sung tiền lẻ",expectedVersion=shift.GetProperty("version").GetInt64()}));
        shift=await Json(await cashier.PostAsJsonAsync($"/api/shifts/{id}/movements",new {type="Out",amount=5000,reason="Mua vật tư",expectedVersion=shift.GetProperty("version").GetInt64()}));
        var product=(await (await admin.PostAsJsonAsync("/api/products",new {categoryId=1,name="Món đóng gói",price=10000,requiresPreparation=false})).Content.ReadFromJsonAsync<Product>())!;
        await AddSimpleRecipe(admin, product.Id);
        async Task<OrderDto> Sale(string method){var order=await NewOrder(server);order=await Order(await server.PostAsJsonAsync($"/api/orders/{order.Id}/items",new {productId=product.Id,quantity=1,expectedOrderVersion=order.Version}));order=await Order(await server.PostAsJsonAsync($"/api/orders/{order.Id}/submit",new {expectedOrderVersion=order.Version}));Assert.Equal("Delivered",order.Items[0].PreparationStatus);return await Order(await cashier.PostAsJsonAsync($"/api/orders/{order.Id}/payment",new {method,cashReceived=method=="Cash"?(decimal?)50000:null,expectedOrderVersion=order.Version}));}
        await Sale("Cash");await Sale("BankTransfer");
        shift=await Json(await cashier.GetAsync($"/api/shifts/{id}"));
        Assert.Equal(125000,shift.GetProperty("expectedCash").GetDecimal());
        Assert.Equal(10000,shift.GetProperty("cashSales").GetDecimal());Assert.Equal(10000,shift.GetProperty("bankSales").GetDecimal());
        shift=await Json(await cashier.PostAsJsonAsync($"/api/shifts/{id}/close",new {countedCash=124000,expectedVersion=shift.GetProperty("version").GetInt64()}));
        Assert.Equal(-1000,shift.GetProperty("difference").GetDecimal());
        Assert.Equal(HttpStatusCode.Conflict,(await cashier.PostAsJsonAsync($"/api/shifts/{id}/close",new {countedCash=124000,expectedVersion=shift.GetProperty("version").GetInt64()})).StatusCode);
        var today=DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7)).ToString("yyyy-MM-dd");
        var report=await Json(await admin.GetAsync($"/api/reports/revenue?fromDate={today}&toDate={today}"));
        Assert.Equal(20000,report.GetProperty("byShift").EnumerateArray().Single(s=>s.GetProperty("shiftId").ValueKind!=JsonValueKind.Null && s.GetProperty("shiftId").GetInt32()==id).GetProperty("revenue").GetDecimal());
        var top=await Json(await admin.GetAsync($"/api/reports/top-products?fromDate={today}&toDate={today}&limit=20"));
        Assert.Equal(2,top.EnumerateArray().Single(p=>p.GetProperty("productId").GetInt32()==product.Id).GetProperty("quantity").GetInt32());
        Assert.Equal(HttpStatusCode.BadRequest,(await admin.GetAsync("/api/reports/revenue?fromDate=2026-12-08&toDate=2026-12-01")).StatusCode);
    }
    [Fact] public async Task AreasAndProformaStatusWorkWithoutClosingTheOrder()
    {
        using var admin=await fixture.Client("admin.test");
        var area=await Json(await admin.PostAsJsonAsync("/api/areas",new {name="Sân vườn test"}));
        var table=await Json(await admin.PostAsJsonAsync("/api/tables",new {code="K"+Guid.NewGuid().ToString("N")[..10],name="Bàn sân vườn",areaId=area.GetProperty("id").GetInt32()}));
        Assert.Equal(HttpStatusCode.BadRequest,(await admin.PutAsJsonAsync($"/api/areas/{area.GetProperty("id").GetInt32()}/active",new {isActive=false})).StatusCode);
        var o=await Order(await admin.PostAsJsonAsync("/api/orders",new {orderType="DineIn",tableId=table.GetProperty("id").GetInt32()}));
        o=await Order(await admin.PostAsJsonAsync($"/api/orders/{o.Id}/items",new {productId=2,quantity=1,expectedOrderVersion=o.Version}));
        var preview=await Order(await admin.GetAsync($"/api/orders/{o.Id}/proforma"));Assert.Null(preview.ProformaPrintedAt);
        o=await Order(await admin.PostAsJsonAsync($"/api/orders/{o.Id}/proforma",new {expectedOrderVersion=o.Version}));Assert.NotNull(o.ProformaPrintedAt);Assert.Equal("Open",o.Status);
        var tables=await Json(await admin.GetAsync("/api/tables"));
        Assert.Equal("Proforma",tables.EnumerateArray().Single(t=>t.GetProperty("id").GetInt32()==table.GetProperty("id").GetInt32()).GetProperty("status").GetString());
        o=await Order(await admin.PostAsJsonAsync($"/api/orders/{o.Id}/items",new {productId=2,quantity=1,expectedOrderVersion=o.Version}));Assert.Null(o.ProformaPrintedAt);
    }
}
