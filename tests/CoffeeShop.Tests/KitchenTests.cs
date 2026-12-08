using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
namespace CoffeeShop.Tests;
public partial class MySqlApiTests
{
    private static async Task<JsonElement> RequestCancellation(HttpClient sender,OrderDto order,int[] ids,bool whole=false,string reason="Khách đổi món")=>
        await Json(await sender.PostAsJsonAsync($"/api/orders/{order.Id}/cancellation-requests",new {expectedOrderVersion=order.Version,reason,wholeOrder=whole,itemIds=ids}));
    private static async Task<OrderDto> ApprovedCancellation(HttpClient sender,HttpClient kitchen,OrderDto order,int[] ids,bool whole=false)
    {
        var r=await RequestCancellation(sender,order,ids,whole);
        await Json(await kitchen.PostAsJsonAsync($"/api/cancellation-requests/{r.GetProperty("id").GetInt32()}/review",new {expectedVersion=1,approve=true,reason="Bếp đồng ý"}));
        return (await sender.GetFromJsonAsync<OrderDto>($"/api/orders/{order.Id}"))!;
    }
    [Fact] public async Task KitchenReviewsRequiredReasonAndPendingRequestFreezesOnlySelectedItems()
    {
        using var admin=await fixture.Client("admin.test");using var server=await fixture.Client("server.test");using var chef=await fixture.Client("barista.test");using var cashier=await fixture.Client("cashier.test");
        var(p,i)=await StockedProduct(admin);var o=await NewOrder(server);o=await AddTo(server,o,p.Id,2);o=await AddTo(server,o,p.Id);o=await Send(server,o);var itemId=o.Items[0].Id;
        Assert.Equal(HttpStatusCode.BadRequest,(await server.PostAsJsonAsync($"/api/orders/{o.Id}/cancellation-requests",new {expectedOrderVersion=o.Version,reason=" ",itemIds=new[]{itemId}})).StatusCode);
        var r=await RequestCancellation(server,o,[itemId]);var id=r.GetProperty("id").GetInt32();
        Assert.Equal(94,await Stock(admin,i.Id));o=(await server.GetFromJsonAsync<OrderDto>($"/api/orders/{o.Id}"))!;
        Assert.Equal(id,o.Items.Single(x=>x.Id==itemId).PendingCancellationRequestId);
        Assert.Equal(HttpStatusCode.Conflict,(await chef.PutAsJsonAsync($"/api/orders/{o.Id}/items/{itemId}/preparation",new {expectedOrderVersion=o.Version,status="Preparing"})).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict,(await cashier.PostAsJsonAsync($"/api/orders/{o.Id}/payment",new {expectedOrderVersion=o.Version,method="BankTransfer"})).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict,(await server.PostAsJsonAsync($"/api/orders/{o.Id}/cancellation-requests",new {expectedOrderVersion=o.Version,reason="Trùng",itemIds=new[]{itemId}})).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden,(await cashier.PostAsJsonAsync($"/api/cancellation-requests/{id}/review",new {expectedVersion=1,approve=true,reason="Không có quyền"})).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest,(await chef.PostAsJsonAsync($"/api/cancellation-requests/{id}/review",new {expectedVersion=1,approve=true,reason=" "})).StatusCode);
        // A different line may still advance while the selected line is frozen.
        o=await Step(chef,o,o.Items[1].Id,"Preparing");
        var notifications=await Json(await chef.GetAsync("/api/notifications"));Assert.Contains(notifications.GetProperty("items").EnumerateArray(),n=>n.GetProperty("cancellationRequestId").GetInt32()==id);
        var reviewed=await Json(await chef.PostAsJsonAsync($"/api/cancellation-requests/{id}/review",new {expectedVersion=1,approve=true,reason="Chưa pha, đồng ý hủy"}));
        Assert.Equal("Approved",reviewed.GetProperty("status").GetString());Assert.Equal(98,await Stock(admin,i.Id));
        Assert.Equal("Chưa pha, đồng ý hủy",reviewed.GetProperty("reviewReason").GetString());Assert.NotEqual(JsonValueKind.Null,reviewed.GetProperty("reviewedAt").ValueKind);
        Assert.Equal(2,reviewed.GetProperty("items")[0].GetProperty("quantity").GetInt32());Assert.True(reviewed.GetProperty("items")[0].GetProperty("stockReturned").GetBoolean());
        var feedback=await Json(await server.GetAsync("/api/notifications"));var n=feedback.GetProperty("items").EnumerateArray().Single(n=>n.GetProperty("cancellationRequestId").GetInt32()==id);
        Assert.Contains("đồng ý",n.GetProperty("title").GetString());(await server.PostAsync($"/api/notifications/{n.GetProperty("id").GetInt32()}/read",null)).EnsureSuccessStatusCode();
        Assert.Equal(HttpStatusCode.NotFound,(await cashier.PostAsync($"/api/notifications/{n.GetProperty("id").GetInt32()}/read",null)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden,(await cashier.GetAsync($"/api/cancellation-requests/{id}")).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict,(await chef.PostAsJsonAsync($"/api/cancellation-requests/{id}/review",new {expectedVersion=1,approve=true,reason="Lặp"})).StatusCode);
    }
    [Fact] public async Task RejectedRequestKeepsStockAndPreparingNeedsKitchenApprovalNotManagerCode()
    {
        using var admin=await fixture.Client("admin.test");using var cashier=await fixture.Client("cashier.test");using var staff=await fixture.Client("staff.test");using var chef=await fixture.Client("barista.test");
        var(p,i)=await StockedProduct(admin);var o=await Send(staff,await AddTo(staff,await NewOrder(staff),p.Id));o=await Step(chef,o,o.Items[0].Id,"Preparing");
        Assert.Equal(HttpStatusCode.Gone,(await admin.PostAsJsonAsync($"/api/orders/{o.Id}/items/{o.Items[0].Id}/cancellation-code",new {expectedOrderVersion=o.Version})).StatusCode);
        var r=await RequestCancellation(cashier,o,[o.Items[0].Id]);var id=r.GetProperty("id").GetInt32();
        await Json(await chef.PostAsJsonAsync($"/api/cancellation-requests/{id}/review",new {expectedVersion=1,approve=false,reason="Đã pha gần xong"}));
        Assert.Equal(98,await Stock(admin,i.Id));o=(await cashier.GetFromJsonAsync<OrderDto>($"/api/orders/{o.Id}"))!;Assert.Equal("Preparing",o.Items[0].PreparationStatus);Assert.Null(o.Items[0].PendingCancellationRequestId);
        r=await RequestCancellation(cashier,o,[o.Items[0].Id]);id=r.GetProperty("id").GetInt32();
        var results=await Task.WhenAll(Enumerable.Range(0,2).Select(_=>chef.PostAsJsonAsync($"/api/cancellation-requests/{id}/review",new {expectedVersion=1,approve=true,reason="Bếp xác nhận bỏ mẻ"})));
        Assert.Single(results,x=>x.StatusCode==HttpStatusCode.OK);Assert.Single(results,x=>x.StatusCode==HttpStatusCode.Conflict);
        Assert.Equal(98,await Stock(admin,i.Id));o=(await cashier.GetFromJsonAsync<OrderDto>($"/api/orders/{o.Id}"))!;Assert.Equal("Cancelled",o.Items[0].PreparationStatus);Assert.False(o.Items[0].StockReturned);
        var history=await Json(await admin.GetAsync($"/api/cancellation-requests?orderId={o.Id}"));Assert.Equal(2,history.GetProperty("totalCount").GetInt32());
    }
    [Fact] public async Task WholeOrderCanBeRequestedByCashierAndIsLockedUntilKitchenDecision()
    {
        using var admin=await fixture.Client("admin.test");using var staff=await fixture.Client("staff.test");using var cashier=await fixture.Client("cashier.test");using var chef=await fixture.Client("barista.test");
        var(p,i)=await StockedProduct(admin);var table=await NewTable(admin);var o=await AddTo(staff,await AtTable(staff,table),p.Id,2);o=await Send(staff,o);o=await AddTo(staff,o,p.Id);
        var r=await RequestCancellation(cashier,o,[],true);var id=r.GetProperty("id").GetInt32();o=(await staff.GetFromJsonAsync<OrderDto>($"/api/orders/{o.Id}"))!;
        Assert.Equal(HttpStatusCode.Conflict,(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/items",new {productId=p.Id,quantity=1,expectedOrderVersion=o.Version})).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict,(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/submit",new {expectedOrderVersion=o.Version})).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict,(await staff.PostAsJsonAsync($"/api/orders/{o.Id}/transfer",new {tableId=await NewTable(admin),expectedOrderVersion=o.Version})).StatusCode);
        await Json(await chef.PostAsJsonAsync($"/api/cancellation-requests/{id}/review",new {expectedVersion=1,approve=true,reason="Khách rời quán"}));
        Assert.Equal(100,await Stock(admin,i.Id));var closed=(await cashier.GetFromJsonAsync<OrderDto>($"/api/orders/{o.Id}"))!;Assert.Equal("Cancelled",closed.Status);Assert.All(closed.Items,x=>Assert.Equal("Cancelled",x.PreparationStatus));
        var tables=await Json(await admin.GetAsync("/api/tables"));Assert.Equal("Empty",tables.EnumerateArray().Single(t=>t.GetProperty("id").GetInt32()==table).GetProperty("status").GetString());
    }
    [Fact] public async Task EmployeeCannotReviewOwnRequestAndUnrelatedUserCannotReadIt()
    {
        using var admin=await fixture.Client("admin.test");using var staff=await fixture.Client("staff.test");using var chef=await fixture.Client("barista.test");using var server=await fixture.Client("server.test");
        var(p,_)=await StockedProduct(admin);var o=await AddTo(staff,await NewOrder(staff),p.Id);var r=await RequestCancellation(staff,o,[o.Items[0].Id]);var id=r.GetProperty("id").GetInt32();
        Assert.Equal(HttpStatusCode.Forbidden,(await staff.PostAsJsonAsync($"/api/cancellation-requests/{id}/review",new {expectedVersion=1,approve=true,reason="Tự duyệt"})).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden,(await server.GetAsync($"/api/cancellation-requests/{id}")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden,(await chef.PostAsJsonAsync($"/api/orders/{o.Id}/cancellation-requests",new {expectedOrderVersion=o.Version,reason="Bếp tự gửi",itemIds=new[]{o.Items[0].Id}})).StatusCode);
    }
    [Fact] public async Task ProductImagesRequireAdminValidateTypesAndCanResetToDefault()
    {
        using var admin=await fixture.Client("admin.test");using var staff=await fixture.Client("staff.test");var(p,_)=await StockedProduct(admin);
        static MultipartFormDataContent File(byte[] data,string name){var form=new MultipartFormDataContent();form.Add(new ByteArrayContent(data),"file",name);return form;}
        var png=Convert.FromBase64String("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jF1sAAAAASUVORK5CYII=");
        using(var f=File(png,"photo.png"))Assert.Equal(HttpStatusCode.Forbidden,(await staff.PostAsync($"/api/products/{p.Id}/image",f)).StatusCode);
        using(var f=File(System.Text.Encoding.UTF8.GetBytes("<svg onload='alert(1)'/>"),"fake.png"))Assert.Equal(HttpStatusCode.BadRequest,(await admin.PostAsync($"/api/products/{p.Id}/image",f)).StatusCode);
        using(var f=File(png,"photo.png")){var image=await Json(await admin.PostAsync($"/api/products/{p.Id}/image",f));Assert.StartsWith("/uploads/products/",image.GetProperty("imagePath").GetString());}
        var result=await Json(await admin.DeleteAsync($"/api/products/{p.Id}/image"));Assert.Equal(JsonValueKind.Null,result.GetProperty("imagePath").ValueKind);
    }
}
