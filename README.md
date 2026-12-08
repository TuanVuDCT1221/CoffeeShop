# CoffeeShop — Quản lý quán cà phê

Đồ án môn Công nghệ .NET dành cho nhóm 2 sinh viên. Hệ thống hỗ trợ bán hàng tại quán và mang đi, phối hợp giữa phục vụ/thu ngân với bếp, quản lý nguyên liệu và theo dõi doanh thu.

Ứng dụng dùng **ASP.NET Core Web API (.NET 9), Entity Framework Core, Pomelo MySQL và ASP.NET Core Identity/JWT**. Giao diện HTML/CSS/JavaScript gọi API, nằm trong `wwwroot`, dùng được trên máy tính và điện thoại. Kiến trúc: **Controller → Service → DbContext → MySQL**.

## Chức năng

- **Tài khoản và phân quyền:** quản lý, nhân viên, phục vụ, thu ngân, pha chế; tạo/khóa tài khoản, đổi mật khẩu, phân nhiệm vụ.
- **Khu vực và bàn:** quản lý khu vực/bàn, lọc sơ đồ bàn, chuyển bàn, gộp bàn và tách một/nhiều món theo số lượng.
- **Thực đơn:** danh mục, món, giá bán, ảnh thật/ảnh mặc định và trạng thái khả dụng. Món thêm là một danh mục thông thường, gồm sữa đặc, trân châu, khăn lạnh…
- **Bán hàng:** tại bàn/mang đi; gọi món nháp, ghi chú, gửi order, giữ tên/giá lúc gọi và xác nhận giao. Khung bàn 3 hàng × 5 cột; bàn, món và giỏ đơn cuộn riêng.
- **Pha chế:** chờ làm → bắt đầu → hoàn tất; ghi thời gian thực hiện. Chờ bắt đầu quá 1 phút báo vàng; đang làm quá 5 phút báo đỏ.
- **Hủy có xác nhận:** quầy gửi yêu cầu kèm lý do cho một/nhiều món hoặc toàn bộ đơn; bếp/quản lý đồng ý hoặc từ chối kèm phản hồi. Không ai được tự duyệt yêu cầu của mình. Lưu người, thời gian, lý do, món, số lượng, kết quả và thông báo hai chiều.
- **Tạm tính và thanh toán:** xem phiếu tạm tính/hóa đơn, tiền mặt và tiền thừa, QR chuyển khoản do quản lý cấu hình. Nút in hiện xác nhận đã in theo phạm vi đồ án, không mở hộp thoại in của trình duyệt.
- **Ca thu ngân:** mở ca, tiền đầu ca, thu/chi, đóng ca, tiền dự kiến/thực đếm và chênh lệch.
- **Kho và công thức:** nguyên liệu, nhập kho, định lượng từng món, tự trừ kho khi gửi order, kiểm kê, lịch sử nhập/xuất/hoàn và cảnh báo tồn thấp.
- **Báo cáo:** doanh thu theo ngày/ca/phương thức, số đơn, giá trị trung bình, top món và tồn kho.

## Yêu cầu môi trường

Dự án đã được kiểm tra với:

- Visual Studio 2022 **17.14**, workload **ASP.NET and web development**; hoặc .NET CLI.
- **.NET SDK 9.0.305** theo `global.json` (cho phép roll forward trong dòng .NET 9).
- **MySQL 8.0.13** trở lên và MySQL Workbench/CLI. Script có trigger kiểm tra dữ liệu cho phiên bản chưa thực thi CHECK.
- Chrome/Edge hoặc trình duyệt điện thoại. Node.js/Playwright chỉ cần khi chạy test giao diện, không cần để chạy ứng dụng.

## Cài đặt từ đầu

### 1. Lấy mã nguồn

```powershell
git clone https://github.com/TuanVuDCT1221/CoffeeShop.git
cd CoffeeShop
```

### 2. Tạo database

Mở **MySQL Workbench**, kết nối MySQL của máy mình, mở file **`database.sql` ở thư mục gốc** rồi chạy toàn bộ script.

File này đã chứa schema cuối cùng, trigger, vai trò, tài khoản và dữ liệu mẫu. **Không cần chạy thêm các script 01–06 hoặc các lệnh seed khi cài mới.** Chỉ import vào MySQL chưa có database `coffee_shop`; không import chồng lên database đang sử dụng.

Có thể dùng MySQL CLI tại thư mục dự án:

```text
mysql --user=root --password --default-character-set=utf8mb4
mysql> SOURCE database.sql;
```

Dữ liệu có sẵn:

| Dữ liệu | Số lượng |
|---|---:|
| Khu vực: Tầng trệt, Tầng 1, Sân vườn, Ban công | 4 |
| Bàn | 28 |
| Danh mục | 8 |
| Món | 35 |
| Nguyên liệu được theo dõi | 33 |
| Dòng định lượng công thức | 81 |
| Tài khoản demo | 5 |

Mỗi món đều có công thức và đủ tồn ban đầu. Có phiếu nhập đã xác nhận và lịch sử nhập kho. Không theo dõi đá viên/nước lọc; không thêm hóa đơn bán hàng giả vào dữ liệu mẫu.

### 3. Cấu hình ứng dụng

```powershell
Copy-Item src/CoffeeShop.Api/appsettings.Local.example.json src/CoffeeShop.Api/appsettings.Local.json
```

Mở file vừa tạo và cấu hình:

- `ConnectionStrings:CoffeeShop`: điền host, port, tài khoản và **mật khẩu MySQL trên máy mình**, giữ `Database=coffee_shop;DateTimeKind=Utc;`.
- `Jwt:Key`: thay placeholder bằng khóa ngẫu nhiên tối thiểu 32 byte. Có thể tạo bằng PowerShell:

```powershell
[Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(48))
```

Dán kết quả vào `Jwt:Key`. Không dùng nguyên placeholder. `Bootstrap:AdminPassword` chỉ dùng cho lệnh tạo Admin trên database không có tài khoản; không cần cấu hình mục này khi dùng dữ liệu demo đã import.

`appsettings.Local.json` đã được loại khỏi Git và bản publish. Nếu máy đã cấu hình User Secrets/biến môi trường cho dự án, kiểm tra chúng để tránh ghi đè kết nối vừa nhập.

### 4. Build và chạy

**Visual Studio:** mở `CoffeeShop.sln`, chọn `CoffeeShop.Api` làm Startup Project, chọn profile **http**, nhấn F5 hoặc Ctrl+F5.

**.NET CLI:**

```powershell
dotnet restore CoffeeShop.sln
dotnet build CoffeeShop.sln
dotnet run --project src/CoffeeShop.Api --launch-profile http
```

Mở **http://localhost:5207**. Swagger ở **http://localhost:5207/swagger** khi chạy Development. Để thử API, login rồi đưa `accessToken` vào Authorize. Chỉ chạy một phiên ứng dụng dùng cổng 5207.

## Tài khoản demo

Các tài khoản sau chỉ thuộc **database.sql mẫu**, không phải mật khẩu của MySQL hoặc database riêng đang dùng trước đó.

| Tài khoản | Mật khẩu demo | Vai trò và quyền chính |
|---|---|---|
| `admin` | `Admin123456!` | Quản lý: cấu hình, nhân viên, kho, báo cáo và vận hành; không tự duyệt yêu cầu hủy của mình |
| `cashier` | `Cashier123!` | Thu ngân: gửi order, xác nhận giao, yêu cầu hủy, thanh toán và ca |
| `server` | `Server123!` | Phục vụ: gọi/gửi món, giao món, yêu cầu hủy và chuyển/gộp/tách bàn |
| `barista` | `Barista123!` | Bếp: bắt đầu, hoàn tất, duyệt/từ chối hủy; không tự gửi order/hủy hoặc xác nhận giao |
| `staff` | `Staff123456!` | Nhân viên phục vụ/thu ngân; không có quyền pha chế hoặc duyệt hủy |

Quản lý có thể tạo thêm tài khoản và đổi mật khẩu trong ứng dụng. Cần hai tài khoản khác nhau để demo quy trình gửi và duyệt hủy. Tải lại trang sẽ cần đăng nhập lại vì token chỉ giữ trong bộ nhớ.

## Luồng demo

1. Đăng nhập `server` hoặc `cashier`, chọn bàn, thêm món và **Gửi món**.
2. Mở cửa sổ/điện thoại khác, đăng nhập `barista`, vào **Pha chế**, bấm **Bắt đầu → Hoàn tất**.
3. Quầy nhận trạng thái Hoàn tất và thời gian làm; xác nhận **Đã giao**.
4. Thu ngân **Mở ca** trước khi thu tiền, xem **Tạm tính**, rồi thanh toán tiền mặt hoặc chuyển khoản.
5. Muốn hủy: quầy mở **Yêu cầu hủy**, chọn món/toàn bộ đơn và lý do. Bếp vào hàng đợi/thông báo để đồng ý hoặc từ chối kèm lý do. Quản lý kiểm tra lịch sử tại **Yêu cầu hủy**.
6. Đăng nhập `admin` để xem doanh thu, kho, công thức, nhập hàng và kiểm kê.

Ảnh món: **Thực đơn → Ảnh**, nhận PNG/JPEG/WebP tối đa 5 MB. QR: **Cấu hình QR**, nhập thông tin nhận tiền và tải ảnh QR thật; chuyển khoản xác nhận thủ công. Dữ liệu mẫu không có tài khoản ngân hàng hoặc ảnh cá nhân.

## Quy tắc nghiệp vụ

- Món phải có công thức và đủ nguyên liệu đang hoạt động mới gửi được. Thiếu tồn sẽ báo lượng cần/tồn/thiếu và rollback toàn bộ đợt gửi.
- Nguyên liệu trừ đúng định lượng × số lượng, một lần khi Gửi món. Gộp/tách, hoàn tất và thu tiền không trừ thêm.
- Khi bếp đồng ý hủy, món chưa bắt đầu được hoàn theo định lượng **đã xuất**, kể cả khi công thức đã sửa. Món đã bắt đầu/hoàn tất/giao không tự hoàn vật tư đã sử dụng. Món nháp chưa xuất kho nên không hoàn.
- Món đang chờ duyệt hủy tạm khóa thao tác; đơn có yêu cầu chờ không thanh toán/điều chuyển. Đơn đã thanh toán không được hủy.
- Tiền mặt dự kiến của ca = tiền đầu ca + doanh thu tiền mặt + thu thêm − chi; không cộng chuyển khoản hoặc tiền thừa.
- Lưu thời gian UTC, hiển thị/lọc báo cáo theo giờ Việt Nam. Tiền tính bằng đồng; lượng nguyên liệu tối đa 3 chữ số thập phân.

## Dùng trên điện thoại

Máy tính và điện thoại cùng Wi-Fi. Chọn profile **lan** trong Visual Studio hoặc chạy:

```powershell
dotnet run --project src/CoffeeShop.Api --launch-profile lan
```

Tìm IPv4 máy tính bằng `ipconfig`; trên điện thoại mở **`http://<IPv4-máy-tính>:5207`**. Không dùng `localhost` trên điện thoại. Nếu chưa kết nối được, kiểm tra mạng và quyền truy cập cổng 5207. Bấm menu phía trên để đổi chức năng, **Xem đơn/Đóng đơn** để mở/đóng giỏ.

## Cấu trúc dự án

```text
CoffeeShop.sln
src/CoffeeShop.Api/        Web API, service, EF/Identity và giao diện wwwroot
  Controllers/            Endpoint và phân quyền
  Services/               Xử lý nghiệp vụ/giao dịch
  Data/, Models/, DTOs/    Ánh xạ dữ liệu và request/response
  wwwroot/                HTML, CSS, JavaScript, ảnh mặc định
  wwwroot/uploads/        Ảnh do người dùng tải lên (không đưa lên Git)
database.sql              Bản SQL đầy đủ để cài mới và dùng ngay
database/                 Script nâng cấp từng phiên bản và nguồn dữ liệu mẫu
scripts/                  Công cụ tạo/kiểm tra bản SQL bàn giao
tests/                    Test backend và trình duyệt
docs/                     Hướng dẫn kiểm thử và bàn giao
```

## Kiểm thử

```powershell
dotnet test CoffeeShop.sln
```

Test backend dùng MySQL thật và kết nối trong Local/`COFFEESHOP_TEST_CONNECTION`, tự tạo/xóa database `coffee_shop_test_<guid>` riêng; tài khoản MySQL cần quyền tạo database test. Không ghi đơn thử vào `coffee_shop`.

Test giao diện cần Node.js, Chrome, Playwright và PowerShell 7:

```powershell
cd tests/browser
npm install
npm test
npm run test:live
npm run test:e2e
```

`test:live` cần ứng dụng đang chạy tại 5207. `test:e2e` dùng server/database riêng và dọn sau khi chạy; đường dẫn MySQL CLI trong script có thể cần sửa theo máy. Xem [Kiểm thử và demo](docs/KIEM_THU_VA_DEMO.md).

## Thành viên đã có database cũ

Không import lại `database.sql`. Sao lưu trước rồi chạy:

```powershell
dotnet run --project src/CoffeeShop.Api -- --upgrade-database
```

SchemaUpdates giúp áp dụng nâng cấp đúng một lần. Bản hiện tại đã loại bảng `CancellationCodes` của luồng mã hủy cũ; lịch sử hủy hiện hành dùng CancellationRequests/CancellationRequestItems. Các bảng Identity được giữ cho đăng nhập/phân quyền. Ảnh tải lên cần sao lưu riêng cùng database.

Chỉ người duy trì dữ liệu mẫu mới cần chạy `scripts/New-DatabaseSql.ps1`: công cụ tạo database tạm sạch, seed tài khoản/dữ liệu demo rồi xuất `database.sql`, không dump database vận hành.
