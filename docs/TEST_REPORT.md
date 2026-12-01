# Kết quả kiểm tra code khởi tạo

Ngày: 01/12/2026. Cấu hình cuối: .NET SDK 9.0.305, net9.0, EF Core 9.0.20, MySql.EntityFrameworkCore 9.0.20, MySQL Docker 8.4.13, cổng 3307.

## Build và kiểm thử

- `dotnet build CoffeeShop.sln --no-restore -m:1 -nodeReuse:false`: đạt, 0 warning, 0 error.
- Visual Studio 2022 17.14.16: `devenv.com CoffeeShop.sln /Build Release` đạt 5 projects, 0 lỗi, 0 bỏ qua.
- `dotnet test CoffeeShop.sln -c Release --no-restore -m:1 -nodeReuse:false` với COFFEESHOP_TEST_CONNECTION: 9 đạt, 0 lỗi, 0 bỏ qua.
- 7 ca unit test kiểm tra chuyển trạng thái bị cấm, trạng thái kết thúc và dispatch chỉ dành cho giao hàng.
- 2 ca integration xác nhận 59 bảng, 2 view, 3 công thức hoạt động, reconciliation tồn không lệch và UPDATE tồn âm bị CHECK từ chối bằng mã MySQL 3819. Thử UPDATE nằm trong transaction luôn rollback.
- CI được cấu hình dựng MySQL 8.4 mới, chạy DDL/seed/smoke rồi chạy cả 9 tests; trạng thái GitHub Actions phải xem trên repository sau push.

## Database

- DDL khởi tạo thành công trên MySQL 8.4.13: 59 bảng, 2 view, 104 khóa ngoại.
- Lần chạy seed đầu phát hiện thiếu created_at trên ledger, transaction demo rollback. Đã sửa INSERT/SELECT dùng UTC_TIMESTAMP(6), nạp lại thành công.
- `03_smoke_checks.sql`: không có dòng reconciliation lệch; Latte M/L mỗi size 4 nguyên liệu, nước chai 1 nguyên liệu.
- Không có giao dịch bán, nên view tổng thanh toán rỗng đúng kỳ vọng.
- MySQL cài sẵn 8.0.13 không đủ điều kiện CHECK; không sửa database cũ.

## HTTP

- `/health/live`: HTTP 200 Healthy.
- `/health/ready`: HTTP 200 Healthy, truy vấn được schema thật.
- `/api/v1/menu/categories`: HTTP 200, trả danh mục Cà phê và Đóng chai từ MySQL.
- `/openapi/v1.json`: HTTP 200, OpenAPI 3.0.4 trên .NET 9.
- Một lần readiness đầu sau chuyển phiên bản gặp timeout kết nối; kiểm tra lại đạt (119 ms), menu 16 ms. Đây là smoke check máy phát triển, chưa phải kiểm thử tải/UAT hay cam kết p95.

## Giới hạn

Đây là code khởi tạo kết nối và cấu trúc solution. Chưa nghiệm thu UAT-01 đến UAT-13, auth/JWT, command bán hàng/kho/thu hoàn, worker, SignalR và frontend. Độ đầy đủ mô hình lưu trữ không chứng minh các nghiệp vụ đó đã được triển khai.

Secret phát triển lưu ngoài Git trong .env và appsettings.Local.json. Các password trong workflow chỉ dùng cho database CI dùng xong hủy, không phải tài khoản trên máy hoặc triển khai.
