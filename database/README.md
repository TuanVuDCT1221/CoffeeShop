# Database CoffeeShop

**Cài mới:** chỉ import [database.sql](../database.sql) ở thư mục gốc. File đã có schema cuối cùng, trigger, 5 vai trò/tài khoản demo, 4 khu vực, 28 bàn, 8 danh mục, 35 món, 33 nguyên liệu, 81 dòng công thức và phiếu nhập tồn ban đầu. Xem README gốc để cấu hình và chạy.

Không import chồng lên database đang sử dụng. database.sql được tạo từ database mẫu độc lập, không chứa dữ liệu vận hành, cấu hình ngân hàng, ảnh người dùng hoặc mật khẩu MySQL/JWT của máy phát triển.

## Nâng cấp database cũ

Sao lưu trước rồi chạy `dotnet run --project src/CoffeeShop.Api -- --upgrade-database`. Không chạy lại 01 hoặc import database.sql để nâng cấp.

- 01: schema ban đầu, Identity, danh mục/món/bàn.
- 02: trigger validation cho MySQL 8.0.13.
- 03: khu vực, pha chế, ca, kho/công thức/kiểm kê, QR.
- 04: gộp/tách, snapshot xuất nguyên liệu và lịch sử thao tác.
- 05: yêu cầu bếp duyệt hủy, thông báo và ảnh món.
- 06: bỏ CancellationCodes của quy trình mã hủy đã ngừng dùng.

Các script cũ giữ lại để nâng cấp tuần tự. SchemaUpdates ngăn áp dụng hai lần. Những bảng Identity vẫn được giữ theo mô hình ASP.NET Core Identity; chúng không phải bảng nghiệp vụ dư thừa.

## Tạo lại SQL bàn giao

Sau khi build Debug và cấu hình Local trên máy duy trì:

```powershell
./scripts/New-DatabaseSql.ps1
./scripts/Test-DatabaseSql.ps1
```

Công cụ tạo database `coffee_shop_export_<guid>`, áp dụng schema và seed demo, rồi xuất root database.sql. Công cụ kiểm tra import vào `coffee_shop_import_<guid>`, đối chiếu dữ liệu, thử đăng nhập và bán hàng, sau đó dọn database tạm. Cả hai chỉ dọn tên database do chính lần chạy sinh ra. Có thể truyền `-MySqlBin` nếu MySQL CLI cài khác vị trí mặc định.

`demo-menu.json` là nguồn dữ liệu món/nguyên liệu/công thức. Tài khoản demo tạo bằng UserManager nên password hash đúng chuẩn Identity. SQL chuẩn hóa tên bảng khớp model để dùng cả trên MySQL phân biệt hoa/thường; không gắn DEFINER của máy xuất.
