using System.Data;
using CoffeeShop.Api.Data;
using CoffeeShop.Api.DTOs;
using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;
namespace CoffeeShop.Api.Services;

public class OperationSettingsService(AppDbContext db, IWebHostEnvironment env)
{
    public async Task<List<Area>> Areas(CancellationToken ct) => await db.Areas.AsNoTracking().OrderBy(a => a.Id).ToListAsync(ct);
    public async Task<Area> Area(int? id, CategoryRequest request, CancellationToken ct)
    {
        var row = id is int key ? await db.Areas.FindAsync([key],ct) ?? throw BusinessException.Missing() : new Area();
        row.Name = BusinessRules.Text(request.Name); if (id is null) db.Areas.Add(row);
        await db.SaveChangesAsync(ct); return row;
    }
    public async Task<Area> AreaActive(int id, bool active, CancellationToken ct)
    {
        await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted,ct);
        var rows = await db.Areas.FromSqlInterpolated($"SELECT * FROM Areas WHERE Id={id} FOR UPDATE").ToListAsync(ct);
        var area = rows.SingleOrDefault() ?? throw BusinessException.Missing();
        if (!active && await db.CafeTables.AnyAsync(t => t.AreaId == id && t.IsActive,ct))
            throw BusinessException.Bad("AREA_IN_USE","Hãy ngừng hoặc chuyển các bàn sang khu vực khác trước.");
        area.IsActive = active; await db.SaveChangesAsync(ct); await tx.CommitAsync(ct); return area;
    }
    public async Task<ShopSetting> Payment(CancellationToken ct) => await db.ShopSettings.AsNoTracking().SingleAsync(x => x.Id == 1,ct);
    public async Task<ShopSetting> SavePayment(PaymentSettingRequest request,CancellationToken ct)
    {
        var setting = await db.ShopSettings.SingleAsync(x => x.Id == 1,ct);
        setting.BankName = request.BankName?.Trim() ?? ""; setting.AccountName = request.AccountName?.Trim() ?? ""; setting.AccountNumber = request.AccountNumber?.Trim() ?? "";
        await db.SaveChangesAsync(ct); return setting;
    }
    public async Task<ShopSetting> Qr(IFormFile file, CancellationToken ct)
    {
        if (file.Length is <= 0 or > 2097152) throw BusinessException.Bad("INVALID_QR_IMAGE","Ảnh QR tối đa 2 MB.");
        await using var buffer = new MemoryStream(); await file.CopyToAsync(buffer,ct); var bytes = buffer.ToArray();
        var extension = bytes.Length>=8 && bytes.AsSpan(0,8).SequenceEqual(new byte[] {137,80,78,71,13,10,26,10}) ? ".png"
            : bytes.Length>=3 && bytes[0]==255 && bytes[1]==216 && bytes[2]==255 ? ".jpg"
            : bytes.Length>=12 && System.Text.Encoding.ASCII.GetString(bytes,0,4)=="RIFF" && System.Text.Encoding.ASCII.GetString(bytes,8,4)=="WEBP" ? ".webp" : null;
        if (extension is null) throw BusinessException.Bad("INVALID_QR_IMAGE","Chỉ nhận ảnh PNG, JPEG hoặc WebP.");
        var folder = Path.Combine(env.WebRootPath,"uploads","payments"); Directory.CreateDirectory(folder);
        var name = Guid.NewGuid().ToString("N")+extension;
        await File.WriteAllBytesAsync(Path.Combine(folder,name),bytes,ct);
        var setting = await db.ShopSettings.SingleAsync(x => x.Id==1,ct);
        setting.QrImagePath = "/uploads/payments/"+name; await db.SaveChangesAsync(ct); return setting;
    }
}
