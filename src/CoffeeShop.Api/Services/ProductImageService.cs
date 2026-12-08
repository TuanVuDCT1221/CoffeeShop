using CoffeeShop.Api.Data;
using CoffeeShop.Api.Models;
using Microsoft.EntityFrameworkCore;
namespace CoffeeShop.Api.Services;
public class ProductImageService(AppDbContext db,IWebHostEnvironment env)
{
    public async Task<Product> Upload(int id,IFormFile file,CancellationToken ct)
    {
        if(file.Length is <=0 or >5242880)throw BusinessException.Bad("INVALID_PRODUCT_IMAGE","Ảnh món tối đa 5 MB.");
        var product=await db.Products.SingleOrDefaultAsync(p=>p.Id==id,ct)??throw BusinessException.Missing();
        await using var buffer=new MemoryStream();await file.CopyToAsync(buffer,ct);var bytes=buffer.ToArray();
        var extension=bytes.Length>=8 && bytes.AsSpan(0,8).SequenceEqual(new byte[]{137,80,78,71,13,10,26,10})?".png"
            :bytes.Length>=3 && bytes[0]==255 && bytes[1]==216 && bytes[2]==255?".jpg"
            :bytes.Length>=12 && System.Text.Encoding.ASCII.GetString(bytes,0,4)=="RIFF" && System.Text.Encoding.ASCII.GetString(bytes,8,4)=="WEBP"?".webp":null;
        if(extension is null)throw BusinessException.Bad("INVALID_PRODUCT_IMAGE","Chọn ảnh PNG, JPEG hoặc WebP.");
        var folder=Path.Combine(env.WebRootPath,"uploads","products");Directory.CreateDirectory(folder);
        var name=Guid.NewGuid().ToString("N")+extension;var path=Path.Combine(folder,name);
        await File.WriteAllBytesAsync(path,bytes,ct);product.ImagePath="/uploads/products/"+name;
        try{await db.SaveChangesAsync(ct);}catch{File.Delete(path);throw;}
        return product;
    }
    public async Task<Product> Remove(int id,CancellationToken ct)
    {
        var product=await db.Products.SingleOrDefaultAsync(p=>p.Id==id,ct)??throw BusinessException.Missing();
        product.ImagePath=null;await db.SaveChangesAsync(ct);return product;
    }
}
