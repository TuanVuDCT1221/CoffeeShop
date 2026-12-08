using System.Net;
using System.Net.Http.Json;
using CoffeeShop.Api.DTOs;
using MySqlConnector;
namespace CoffeeShop.Tests;
public partial class MySqlApiTests
{
    [Fact] public async Task ServingRolesCannotCookAndKitchenCannotSendDeliverOrInitiateCancellation()
    {
        using var admin=await fixture.Client("admin.test");using var chef=await fixture.Client("barista.test");using var cashier=await fixture.Client("cashier.test");
        var(p,_)=await StockedProduct(admin);var order=await Send(cashier,await AddTo(cashier,await NewOrder(cashier),p.Id));var item=order.Items[0];
        foreach(var role in new[]{"staff.test","server.test","cashier.test"})
        {
            using var serving=await fixture.Client(role);
            Assert.Equal(HttpStatusCode.Forbidden,(await serving.PutAsJsonAsync($"/api/orders/{order.Id}/items/{item.Id}/preparation",new {expectedOrderVersion=order.Version,status="Preparing"})).StatusCode);
            Assert.Equal(HttpStatusCode.Forbidden,(await serving.GetAsync("/api/preparation/items")).StatusCode);
        }
        Assert.Equal(HttpStatusCode.Forbidden,(await chef.PostAsJsonAsync($"/api/orders/{order.Id}/submit",new {expectedOrderVersion=order.Version})).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden,(await chef.PostAsJsonAsync($"/api/orders/{order.Id}/cancellation-requests",new {expectedOrderVersion=order.Version,reason="Bếp tự hủy",itemIds=new[]{item.Id}})).StatusCode);
        order=await Step(chef,order,item.Id,"Preparing");order=await Step(chef,order,item.Id,"Done");
        Assert.Equal(HttpStatusCode.Forbidden,(await chef.PutAsJsonAsync($"/api/orders/{order.Id}/items/{item.Id}/preparation",new {expectedOrderVersion=order.Version,status="Delivered"})).StatusCode);
        order=await Step(cashier,order,item.Id,"Delivered");Assert.Equal("Delivered",order.Items[0].PreparationStatus);
    }
    [Fact] public async Task CompletionPreservesStartedAtAndReportsActualMinutesToSalesAndKitchen()
    {
        using var admin=await fixture.Client("admin.test");using var chef=await fixture.Client("barista.test");using var staff=await fixture.Client("staff.test");
        var(p,_)=await StockedProduct(admin);var order=await Send(staff,await AddTo(staff,await NewOrder(staff),p.Id));var itemId=order.Items[0].Id;
        Assert.NotNull(order.Items[0].SentAt);Assert.Null(order.Items[0].StartedAt);
        order=await Step(chef,order,itemId,"Preparing");Assert.NotNull(order.Items[0].StartedAt);Assert.Null(order.Items[0].CompletedAt);
        await using var c=new MySqlConnection(fixture.ConnectionString);await c.OpenAsync();
        await using var command=new MySqlCommand("UPDATE OrderItems SET StartedAt=UTC_TIMESTAMP(6)-INTERVAL 6 MINUTE WHERE Id=@id",c);command.Parameters.AddWithValue("@id",itemId);await command.ExecuteNonQueryAsync();
        order=await Step(chef,order,itemId,"Done");var done=order.Items[0];
        Assert.NotNull(done.CompletedAt);Assert.InRange(done.PreparationMinutes!.Value,6m,6.2m);Assert.True(done.CompletedAt>done.StartedAt);
        var seen=(await staff.GetFromJsonAsync<OrderDto>($"/api/orders/{order.Id}"))!;Assert.Equal(done.PreparationMinutes,seen.Items[0].PreparationMinutes);Assert.Equal("Done",seen.Items[0].PreparationStatus);Assert.Equal(done.PreparationMinutes,seen.PreparationMinutes);
        var queue=await Json(await chef.GetAsync("/api/preparation/items"));var row=queue.EnumerateArray().Single(r=>r.GetProperty("itemId").GetInt32()==itemId);
        Assert.NotEqual(System.Text.Json.JsonValueKind.Null,row.GetProperty("startedAt").ValueKind);Assert.NotEqual(System.Text.Json.JsonValueKind.Null,row.GetProperty("completedAt").ValueKind);Assert.True(row.TryGetProperty("serverTime",out _));
        order=await Step(staff,order,itemId,"Delivered");Assert.Equal(done.PreparationMinutes,order.Items[0].PreparationMinutes);
    }
    [Fact] public async Task ManagerAlsoCannotApproveOwnCancellationRequest()
    {
        using var admin=await fixture.Client("admin.test");using var chef=await fixture.Client("barista.test");
        var(p,_)=await StockedProduct(admin);var order=await AddTo(admin,await NewOrder(admin),p.Id);var request=await RequestCancellation(admin,order,[order.Items[0].Id]);var id=request.GetProperty("id").GetInt32();
        Assert.Equal(HttpStatusCode.Forbidden,(await admin.PostAsJsonAsync($"/api/cancellation-requests/{id}/review",new {expectedVersion=1,approve=true,reason="Tự duyệt"})).StatusCode);
        var accepted=await Json(await chef.PostAsJsonAsync($"/api/cancellation-requests/{id}/review",new {expectedVersion=1,approve=true,reason="Bếp xác nhận"}));Assert.Equal("Approved",accepted.GetProperty("status").GetString());
    }
}
