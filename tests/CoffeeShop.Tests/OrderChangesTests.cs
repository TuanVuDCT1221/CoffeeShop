using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
using MySqlConnector;

namespace CoffeeShop.Tests;
public partial class MySqlApiTests
{
    private async Task<(Product product,Ingredient ingredient)> StockedProduct(HttpClient admin,decimal amount=2,decimal stock=100)
    {
        var ingredient=(await (await admin.PostAsJsonAsync("/api/inventory/ingredients",new {name="Hủy tách "+Guid.NewGuid().ToString("N")[..10],unit="g",reorderLevel=1})).Content.ReadFromJsonAsync<Ingredient>())!;
        var receipt=await Json(await admin.PostAsJsonAsync("/api/inventory/receipts",new {items=new[]{new {ingredientId=ingredient.Id,quantity=stock}}}));
        await Json(await admin.PostAsJsonAsync($"/api/inventory/receipts/{receipt.GetProperty("id").GetInt32()}/confirm",new {expectedVersion=1}));
        var product=(await (await admin.PostAsJsonAsync("/api/products",new {categoryId=1,name="Món tách "+ingredient.Id,price=25000})).Content.ReadFromJsonAsync<Product>())!;
        await Json(await admin.PutAsJsonAsync($"/api/inventory/recipes/{product.Id}",new {items=new[]{new {ingredientId=ingredient.Id,quantity=amount}}}));
        return (product,ingredient);
    }
    private static async Task<decimal> Stock(HttpClient admin,int ingredientId)=>(await admin.GetFromJsonAsync<List<Ingredient>>("/api/inventory/ingredients"))!.Single(i=>i.Id==ingredientId).StockQuantity;
    private static async Task<OrderDto> AddTo(HttpClient client,OrderDto order,int productId,int quantity=1)=>await Order(await client.PostAsJsonAsync($"/api/orders/{order.Id}/items",new {productId,quantity,expectedOrderVersion=order.Version}));
    private static async Task<OrderDto> Send(HttpClient client,OrderDto order)=>await Order(await client.PostAsJsonAsync($"/api/orders/{order.Id}/submit",new {expectedOrderVersion=order.Version}));
    private async Task<OrderDto> Step(HttpClient client,OrderDto order,int itemId,string status)
    {
        if(status=="Delivered")return await Order(await client.PutAsJsonAsync($"/api/orders/{order.Id}/items/{itemId}/preparation",new {status,expectedOrderVersion=order.Version}));
        using var kitchen=await fixture.Client("barista.test");
        return await Order(await kitchen.PutAsJsonAsync($"/api/orders/{order.Id}/items/{itemId}/preparation",new {status,expectedOrderVersion=order.Version}));
    }
    private static async Task<int> NewTable(HttpClient admin)
    {
        var t=await Json(await admin.PostAsJsonAsync("/api/tables",new {code="X"+Guid.NewGuid().ToString("N")[..10],name="Bàn tách "+Guid.NewGuid().ToString("N")[..4]}));return t.GetProperty("id").GetInt32();
    }
    private static async Task<OrderDto> AtTable(HttpClient client,int tableId)=>await Order(await client.PostAsJsonAsync("/api/orders",new {orderType="DineIn",tableId}));

    [Fact] public async Task PendingCancellationRestoresOriginalRecipeOnceAndKeepsHistory()
    {
        using var admin=await fixture.Client("admin.test");using var server=await fixture.Client("server.test");
        var (p,i)=await StockedProduct(admin);
        var o=await Send(server,await AddTo(server,await NewOrder(server),p.Id,3));
        Assert.Equal(94,await Stock(admin,i.Id));
        await Json(await admin.PutAsJsonAsync($"/api/inventory/recipes/{p.Id}",new {items=new[]{new {ingredientId=i.Id,quantity=7}}}));
        var oldVersion=o.Version;
        o=await ApprovedCancellation(server,admin,o,[o.Items[0].Id]);
        Assert.Equal(100,await Stock(admin,i.Id));Assert.Equal(0,o.Total);
        var cancelled=Assert.Single(o.Items);Assert.Equal("Cancelled",cancelled.PreparationStatus);Assert.True(cancelled.StockReturned);
        Assert.Equal("Khách đổi món",cancelled.CancelReason);Assert.NotNull(cancelled.CancelledAt);Assert.NotNull(cancelled.CancelledByName);
        Assert.Equal(HttpStatusCode.Gone,(await server.PostAsJsonAsync($"/api/orders/{o.Id}/items/{cancelled.Id}/cancel",new {expectedOrderVersion=oldVersion})).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest,(await server.PostAsJsonAsync($"/api/orders/{o.Id}/cancellation-requests",new {expectedOrderVersion=o.Version,reason="Lặp lại",itemIds=new[]{cancelled.Id}})).StatusCode);
        Assert.Equal(100,await Stock(admin,i.Id));
        var moves=await Json(await admin.GetAsync($"/api/inventory/movements?ingredientId={i.Id}"));
        Assert.Single(moves.GetProperty("items").EnumerateArray(),m=>m.GetProperty("type").GetString()=="Return");
    }
    [Fact] public async Task SplitPartialSentQuantityPreservesStockAndRestoresOnlyMovedPortion()
    {
        using var admin=await fixture.Client("admin.test");using var server=await fixture.Client("server.test");
        var (p,i)=await StockedProduct(admin,0.333m);var source=await AtTable(server,await NewTable(admin));
        source=await Send(server,await AddTo(server,source,p.Id,3));Assert.Equal(99.001m,await Stock(admin,i.Id));
        var originalItem=source.Items[0];var targetTableId=await NewTable(admin);
        var target=await Order(await server.PostAsJsonAsync($"/api/orders/{source.Id}/split",new {targetTableId,expectedOrderVersion=source.Version,items=new[]{new {itemId=originalItem.Id,quantity=1}}}));
        var remaining=(await server.GetFromJsonAsync<OrderDto>($"/api/orders/{source.Id}"))!;
        Assert.Equal(2,Assert.Single(remaining.Items).Quantity);Assert.Equal(1,Assert.Single(target.Items).Quantity);
        Assert.Equal("Pending",target.Items[0].PreparationStatus);Assert.Equal(originalItem.UnitPrice,target.Items[0].UnitPrice);Assert.Equal(99.001m,await Stock(admin,i.Id));
        Assert.Equal("Split",Assert.Single(target.Operations!).Type);
        target=await ApprovedCancellation(server,admin,target,[target.Items[0].Id]);
        Assert.Equal(99.334m,await Stock(admin,i.Id));Assert.True(target.Items[0].StockReturned);
        remaining=await ApprovedCancellation(server,admin,remaining,[remaining.Items[0].Id]);
        Assert.Equal(100,await Stock(admin,i.Id));
    }
    [Fact] public async Task MergeChecksBothVersionsFreesSourceAndPaysOnlyActiveItems()
    {
        using var admin=await fixture.Client("admin.test");using var staff=await fixture.Client("staff.test");
        var (p,i)=await StockedProduct(admin);var a=await AtTable(staff,await NewTable(admin));var b=await AtTable(staff,await NewTable(admin));
        a=await AddTo(staff,a,p.Id,2);a=await AddTo(staff,a,p.Id);a=await Send(staff,a);
        a=await ApprovedCancellation(staff,admin,a,[a.Items[1].Id]);
        b=await AddTo(staff,b,p.Id);b=await SubmitAndDeliver(staff,b);
        var stock=await Stock(admin,i.Id);var oldB=b.Version;
        b=await Order(await staff.PostAsJsonAsync($"/api/orders/{b.Id}/proforma",new {expectedOrderVersion=b.Version}));
        Assert.Equal(HttpStatusCode.Conflict,(await staff.PostAsJsonAsync($"/api/orders/{a.Id}/merge",new {targetTableId=b.TableId,expectedOrderVersion=a.Version,expectedTargetOrderVersion=oldB})).StatusCode);
        var total=a.Total+b.Total;var aId=a.Id;var aTable=a.TableId;
        b=await Order(await staff.PostAsJsonAsync($"/api/orders/{a.Id}/merge",new {targetTableId=b.TableId,expectedOrderVersion=a.Version,expectedTargetOrderVersion=b.Version}));
        Assert.Equal(total,b.Total);Assert.Null(b.ProformaPrintedAt);Assert.Equal(stock,await Stock(admin,i.Id));Assert.Equal("Merge",Assert.Single(b.Operations!).Type);
        var old=(await admin.GetFromJsonAsync<OrderDto>($"/api/orders/{aId}"))!;Assert.Equal("Merged",old.Status);Assert.Equal(b.Id,old.MergedIntoOrderId);Assert.Equal("Cancelled",Assert.Single(old.Items).PreparationStatus);
        var tables=await Json(await admin.GetAsync("/api/tables"));Assert.Equal("Empty",tables.EnumerateArray().Single(t=>t.GetProperty("id").GetInt32()==aTable).GetProperty("status").GetString());
        foreach(var item in b.Items.Where(x=>x.PreparationStatus=="Pending").ToList())foreach(var status in new[]{"Preparing","Done","Delivered"})b=await Step(staff,b,item.Id,status);
        b=await Order(await staff.PostAsJsonAsync($"/api/orders/{b.Id}/payment",new {method="Cash",cashReceived=100000,expectedOrderVersion=b.Version}));Assert.Equal(75000,b.Payment!.Amount);
        var today=DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7)).ToString("yyyy-MM-dd");
        var top=await Json(await admin.GetAsync($"/api/reports/top-products?fromDate={today}&toDate={today}&limit=20"));Assert.Equal(3,top.EnumerateArray().Single(x=>x.GetProperty("productId").GetInt32()==p.Id).GetProperty("quantity").GetInt32());
    }
    [Fact] public async Task InvalidSplitRollsBackTargetCreationAndConcurrentSplitHasOneWinner()
    {
        using var admin=await fixture.Client("admin.test");using var staff=await fixture.Client("staff.test");using var chef=await fixture.Client("barista.test");
        var (p,_)=await StockedProduct(admin);var source=await AddTo(staff,await AtTable(staff,await NewTable(admin)),p.Id,2);var targetTableId=await NewTable(admin);
        var body=new {targetTableId,expectedOrderVersion=source.Version,items=new[]{new {itemId=source.Items[0].Id,quantity=3}}};
        Assert.Equal(HttpStatusCode.BadRequest,(await staff.PostAsJsonAsync($"/api/orders/{source.Id}/split",body)).StatusCode);
        var tables=await Json(await admin.GetAsync("/api/tables"));Assert.Equal(JsonValueKind.Null,tables.EnumerateArray().Single(t=>t.GetProperty("id").GetInt32()==targetTableId).GetProperty("openOrderId").ValueKind);
        Assert.Equal(source.Version,(await staff.GetFromJsonAsync<OrderDto>($"/api/orders/{source.Id}"))!.Version);
        Assert.Equal(HttpStatusCode.Forbidden,(await chef.PostAsJsonAsync($"/api/orders/{source.Id}/split",body)).StatusCode);
        var valid=new {targetTableId,expectedOrderVersion=source.Version,items=new[]{new {itemId=source.Items[0].Id,quantity=2}}};
        var results=await Task.WhenAll(Enumerable.Range(0,2).Select(_=>staff.PostAsJsonAsync($"/api/orders/{source.Id}/split",valid)));
        Assert.Single(results,r=>r.StatusCode==HttpStatusCode.OK);Assert.Single(results,r=>r.StatusCode==HttpStatusCode.Conflict);
    }
}
