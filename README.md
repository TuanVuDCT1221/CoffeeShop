# Bộ đặc tả và cơ sở dữ liệu quán cà phê

## Chạy solution Visual Studio

Mở `CoffeeShop.sln` bằng Visual Studio 2022 17.14+, chọn `CoffeeShop.Api` làm startup project. Cài workload ASP.NET and web development, .NET 9 SDK (9.0.305+) và Docker Desktop (Linux containers). Code khởi tạo dùng .NET 9 theo lựa chọn của người dùng để tương thích IDE hiện có; nội dung .NET 10 trong đặc tả gốc được thay thế bởi quyết định này.

Trong PowerShell 7 tại thư mục này, chạy `./scripts/Start-Development.ps1`. Script sinh secret ngẫu nhiên vào `.env` và `src/CoffeeShop.Api/appsettings.Local.json` (đều bị Git bỏ qua), chạy MySQL 8.4 ở `localhost:3307`, restore và test. Cấu hình local có sẵn được giữ nguyên; cần tự điều chỉnh nếu trỏ sang DB khác. TLS Preferred chỉ dùng cho loopback phát triển; triển khai thực dùng TLS bắt buộc và tài khoản runtime tối thiểu quyền.

Chạy F5 hoặc `dotnet run --project src/CoffeeShop.Api --launch-profile http`:

- `http://localhost:5031/health/live`: tiến trình hoạt động.
- `http://localhost:5031/health/ready`: kết nối được schema/menu.
- `http://localhost:5031/api/v1/menu/categories`: danh mục theo Store:Id.
- `http://localhost:5031/openapi/v1.json`: tài liệu API trong Development.

Dùng profile https khi trình diễn HTTPS; trust certificate bằng `dotnet dev-certs https --trust`. Có thể dùng User Secrets hoặc biến môi trường `ConnectionStrings__CoffeeShop` thay cho file local. Biến môi trường ưu tiên hơn file local. Không commit secret.

Kiểm tra `dotnet test CoffeeShop.sln -c Release`. Dừng DB bằng `docker compose stop` để giữ volume và dữ liệu. Init SQL chỉ chạy lần đầu với volume mới, không phải migration.

Code hiện là nền tảng khởi tạo, chưa triển khai đầy đủ đặc tả. Đọc `docs/DATABASE_AUDIT.md` và `docs/TEST_REPORT.md`. SQL là nguồn chuẩn cho schema; không dùng EnsureCreated/Migrate với context chỉ map một phần bảng.

Provider `MySql.EntityFrameworkCore 9.0.20` hỗ trợ EF Core 9 theo [gói chính thức của MySQL](https://www.nuget.org/packages/MySql.EntityFrameworkCore/9.0.20).

Mở Dac_ta_Quan_ly_Quan_Ca_phe.html trong trình duyệt để đọc đặc tả. Dùng bản Markdown khi giao việc cho Codex hoặc sửa nội dung. Thư mục diagrams có sơ đồ ngữ cảnh, luồng đơn online, ghi sổ kho và ERD từng module. SVG phóng to được, DOT dùng để sửa bằng Graphviz. Tu_dien_du_lieu.md liệt kê cột và khóa ngoại.

## Khởi tạo MySQL

Cần một server MySQL 8.0.16 trở lên, client mysql hoặc MySQL Workbench, và tài khoản có quyền tạo schema, bảng, chỉ mục, view và nhập seed. Chạy trên schema mới bằng phiên dùng UTF-8. Trong Workbench, mở từng file và chạy toàn bộ theo thứ tự dưới đây. Với Bash:

```bash
mysql --default-character-set=utf8mb4 -u YOUR_DB_USER -p < 01_schema_mysql8.sql
mysql --default-character-set=utf8mb4 -u YOUR_DB_USER -p < 02_demo_data.sql
mysql --default-character-set=utf8mb4 -u YOUR_DB_USER -p < 03_smoke_checks.sql
```

- 01 tạo schema coffee_shop_webapi, các ràng buộc, view, cửa hàng và dữ liệu tham chiếu.
- 02 là dữ liệu demo tùy chọn và chạy một lần, có bàn, menu, nguyên liệu, công thức, định lượng tùy chọn, vùng giao và khuyến mãi. Tài khoản system-seed bị khóa chỉ để tham chiếu ledger mở đầu.
- 03 chỉ đọc. Mong đợi 59 bảng, 2 view, reconciliation không có dòng lệch và 3 biến thể có công thức nếu đã nạp demo. Chưa nhập dữ liệu giao dịch bán nên view thanh toán rỗng.

Các script cài mới, không dùng để chuyển dữ liệu đang có. Khi chạy lỗi DDL, MySQL có thể đã tạo một phần schema do implicit commit. Làm lại trên schema phát triển mới sau khi kiểm tra nguyên nhân. Khi tích hợp ứng dụng, cấp riêng tài khoản migration và tài khoản runtime, nhập connection string qua secret hoặc biến môi trường, dùng UTC, tùy chọn MySQL SSL phù hợp môi trường, và đối chiếu kiểu generated column/decimal với EF Core. Các generated column phải được mapping là server tạo. Không cấp DELETE/UPDATE trên sổ kho cho tài khoản runtime nếu luồng khác không cần.

Tạo quản trị bằng bootstrap một lần từ secret. Sau khi đăng nhập, tạo thu ngân, phục vụ và pha chế bằng màn quản lý, mở ca, tải QR demo nếu dùng và thực hiện mẻ trân châu trước khi thử bán topping. Bộ tài liệu đặc tả hành vi API, SQL cung cấp mô hình lưu trữ và dữ liệu minh họa. Các use case giao dịch sẽ được triển khai ở Application Service.

Đã kiểm tra tĩnh danh sách bảng, khóa ngoại/cột và khai báo cột INSERT của dữ liệu demo, cùng liên kết sơ đồ và nội dung gói. Môi trường soạn thảo thiếu MySQL server nên chưa thực thi các script trên MySQL. Khi dựng môi trường, chạy mục trên rồi chạy UAT trong đặc tả trước khi tích hợp giao diện đầy đủ.
