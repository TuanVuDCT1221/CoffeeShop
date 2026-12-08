  # Đặc tả hệ thống quản lý quán cà phê sử dụng ASP.NET Core Web API

> Cập nhật triển khai 08/12/2026: đã bổ sung vai trò, khu vực, luồng Draft → Pending → Preparing → Done → Delivered, tạm tính/QR, ca, kho/công thức/kiểm kê và báo cáo theo file đăng ký. Món thêm là một danh mục món thông thường. Các giới hạn phạm vi và trạng thái cũ bên dưới thuộc bản phân tích 1.0; quy tắc triển khai hiện hành xem README và docs/BAN_GIAO_THANH_VIEN_2.md. Kiến trúc Controller → Service → DbContext giữ nguyên; database đã nâng cấp bằng script 03.
Phiên bản đề xuất 1.0, ngày 07/12/2026. Phạm vi dành cho đồ án môn Công nghệ .NET với nhóm 2 sinh viên.

Ghi chú triển khai: solution hiện dùng .NET 9, EF Core 9 và Pomelo 9 để phù hợp Visual Studio 2022 trên máy. MySQL thực tế là 8.0.13, đã bổ sung trigger validation vì phiên bản này chưa thực thi CHECK. Schema MySQL đã có được ánh xạ trực tiếp, chưa baseline migrations. Xem README và docs/BAN_GIAO_THANH_VIEN_2.md để phân biệt chức năng đã có với phần bàn giao. Các đề xuất công nghệ ở mục 7 là phương án phân tích ban đầu.

Hệ thống phục vụ hoạt động bán hàng tại một quán cà phê nhỏ: quản lý thực đơn, bàn, gọi món, pha chế, thanh toán và xem doanh thu. Kiến trúc đề xuất gồm một ứng dụng ASP.NET Core Web API, một cơ sở dữ liệu MySQL và giao diện web đơn giản. Hoàn thành luồng bán hàng từ đầu đến cuối là mục tiêu ưu tiên.

## 1 Cơ sở lựa chọn mô hình

Giao diện cho các nghiệp vụ backend cốt lõi đã được triển khai trong wwwroot: đăng nhập, bán hàng, pha chế, đơn hàng cơ bản, thực đơn, danh mục, bàn, nhân viên và phiếu in. Báo cáo và lọc lịch sử theo ngày đã triển khai trong bản mở rộng 08/12/2026; xem README để chạy ứng dụng.

### 1.1 Đối chiếu với tài liệu học phần

Tài liệu trong thư mục `lý thuyết` gồm:

- `CongNghe_DotNet_Slide_BaiGiang.pptx`: slide 93 phân biệt Web API với MVC và Razor Pages; Web API dùng ControllerBase và trả JSON. Slide 110 trình bày gọi API qua HTTP và chuyển đổi JSON. Các phần C#, LINQ và EF Core cung cấp nền tảng xử lý dữ liệu.
- `Ultimate.ASP.NET.Core.Web.API.Marinko.Spasojevic.Vladimir.Pecanac.CodeMaze.EBooksWorld.ir.pdf`: chương 3 trình bày Onion Architecture, DbContext, migration và service; chương 4 trình bày routing, GET và DTO; chương 5 xử lý lỗi; chương 9–14 trình bày ghi dữ liệu, validation và async; chương 16–19 trình bày phân trang, lọc, tìm kiếm, sắp xếp; chương 27 trình bày Identity, JWT và phân quyền; chương 30 trình bày Swagger.

Trong sách, các nội dung kiến trúc và DTO có thể đối chiếu ở trang in 32–52 và 62–64; Identity và phân quyền ở trang in 277–299; Swagger bắt đầu trang in 320. Trang in khác số trang của trình đọc PDF.

Đây là tài liệu giảng dạy và tham khảo, chưa phải một đề bài chấm điểm riêng cho hệ thống quán cà phê. Các chức năng và phạm vi dưới đây là đề xuất thiết kế theo yêu cầu nhóm 2 người; không xem mọi chương của sách là yêu cầu bắt buộc.

### 1.2 Hiểu đúng Web API trong đề tài

Web API là cách giao diện trao đổi dữ liệu và yêu cầu xử lý với máy chủ qua HTTP. Nó không thay thế mô hình nghiệp vụ hoặc cơ sở dữ liệu.

Ví dụ: nhân viên chọn bàn và món trên giao diện; giao diện gửi `POST /api/orders`; API kiểm tra quyền, kiểm tra bàn và món, lấy giá từ cơ sở dữ liệu rồi lưu đơn; API trả JSON để giao diện hiển thị kết quả. Khi thanh toán, máy chủ tự tính tổng tiền, không tin tổng tiền gửi từ trình duyệt.

```mermaid
flowchart LR
    UI[Giao diện web bán hàng] -->|HTTP và JSON| API[API Controllers]
    API --> S[Services xử lý nghiệp vụ]
    S --> EF[EF Core và AppDbContext]
    EF --> DB[(MySQL)]
```

Controller tiếp nhận yêu cầu và trả mã HTTP; Service xử lý nghiệp vụ; EF Core truy vấn và lưu dữ liệu; DTO quy định các trường được nhận và trả qua API. Giao diện không truy cập trực tiếp MySQL.

## 2 Phạm vi hệ thống

### 2.1 Các giả định

- Một chi nhánh, khoảng 10–20 bàn, dùng nội bộ tại quán.
- Bán tại bàn và mang đi. Đơn mang đi không có bàn.
- Nhân viên phục vụ, thu ngân và pha chế dùng chung vai trò Staff để giảm độ phức tạp; có thể mở màn hình pha chế trên một thiết bị khác.
- Một bàn có tối đa một đơn đang mở. Một đơn thanh toán một lần cho toàn bộ số tiền.
- Mỗi món có một giá và một kích cỡ; khác kích cỡ thì tạo thành món riêng. Đường, đá là ghi chú không làm thay đổi giá.
- Tiền Việt Nam, không thu thêm VAT hoặc phí phục vụ trong bản đồ án. Phiếu thanh toán là chứng từ nội bộ, không phải hóa đơn điện tử thuế.

### 2.2 Chức năng cần hoàn thành

Đăng nhập và phân quyền; quản lý tài khoản nhân viên; danh mục và món; quản lý bàn; tạo đơn, thêm/sửa/bỏ món; ghi nhận pha chế; chuyển bàn; thanh toán; xem và in phiếu; tra cứu lịch sử; thống kê doanh thu và món bán chạy.

### 2.3 Chức năng ngoài phạm vi chính

Kho nguyên liệu và công thức định lượng, nhập hàng và nhà cung cấp, lương và chấm công, nhiều chi nhánh, đặt bàn, khách hàng tự đặt qua QR, giao hàng, tích điểm, voucher, cổng thanh toán, hoàn tiền, tách/gộp đơn và chia thanh toán. Các phần này có thể ghi ở hướng phát triển.

Việc tắt trạng thái bán của món được thực hiện thủ công; hệ thống không tự suy ra hết món từ kho. Doanh thu không đồng nghĩa với lợi nhuận vì hệ thống chưa quản lý chi phí.

## 3 Tác nhân và phân quyền

| Chức năng | Admin là chủ quán hoặc quản lý | Staff là nhân viên |
|---|---|---|
| Đăng nhập, đổi mật khẩu của mình | Có | Có |
| Tạo tài khoản, khóa tài khoản, đặt lại mật khẩu | Có | Không |
| Quản lý danh mục, giá món, cấu hình bàn | Có | Không |
| Xem thực đơn, bật/tắt khả dụng của món | Có | Có |
| Tạo và cập nhật đơn đang mở | Có | Có |
| Ghi nhận pha chế, chuyển bàn, thanh toán | Có | Có |
| Hủy toàn bộ đơn đang mở và ghi lý do | Có | Không |
| Xem đơn đang mở | Toàn bộ | Toàn bộ |
| Xem lịch sử đơn đã đóng | Toàn bộ | Đơn do mình thu tiền trong ngày |
| Xem báo cáo doanh thu | Có | Không |

Khách hàng là người sử dụng dịch vụ tại quán, không có tài khoản và không trực tiếp thao tác phần mềm. Phân quyền phải kiểm tra tại API; việc ẩn nút trên giao diện chỉ hỗ trợ trải nghiệm.

## 4 Yêu cầu chức năng

| Mã | Chức năng | Hành vi và kết quả cần có |
|---|---|---|
| FR01 | Xác thực | Đăng nhập bằng tên đăng nhập và mật khẩu; trả access token và vai trò; thông báo sai thông tin; tài khoản khóa không được truy cập |
| FR02 | Tài khoản nhân viên | Admin tạo tài khoản Staff, sửa tên, khóa/mở khóa, đặt lại mật khẩu; không có đăng ký công khai; không cho tự khóa tài khoản Admin cuối cùng |
| FR03 | Danh mục | Thêm, sửa, xem, ngừng sử dụng danh mục; không ngừng danh mục khi còn món đang bán nếu chưa xử lý các món đó |
| FR04 | Thực đơn | Thêm, sửa tên, danh mục, giá, mô tả; tìm theo tên, lọc danh mục; bật/tắt món; ảnh món là tùy chọn |
| FR05 | Bàn | Thêm, sửa tên/mã bàn, ngừng sử dụng bàn; hiển thị Trống hoặc Có khách dựa trên đơn đang mở; không ngừng bàn đang có đơn |
| FR06 | Tạo đơn | Chọn Tại bàn hoặc Mang đi; tại bàn phải chọn bàn khả dụng; lưu người tạo, thời điểm tạo và mã đơn |
| FR07 | Gọi món | Thêm món còn bán, số lượng nguyên dương, ghi chú tối đa 200 ký tự; cho phép sửa/bỏ dòng chưa hoàn tất pha chế; trả tổng tiền tạm tính |
| FR08 | Pha chế | Xem các dòng món cần làm của đơn đang mở; đánh dấu hoàn tất từng dòng; giao diện có nút tải lại, chưa cần cập nhật thời gian thực |
| FR09 | Chuyển bàn | Chuyển toàn bộ đơn đang mở sang một bàn trống đang hoạt động; bàn cũ trở về trống; không chuyển vào bàn có đơn |
| FR10 | Hủy đơn | Admin hủy đơn đang mở với lý do bắt buộc; lưu người hủy và thời điểm; giải phóng bàn; đơn hủy không tính doanh thu |
| FR11 | Thanh toán | Chọn Tiền mặt hoặc Chuyển khoản đã xác nhận thủ công; API tính tổng tiền; lưu người thu, thời điểm, phương thức; đóng đơn và giải phóng bàn |
| FR12 | Phiếu thanh toán | Hiển thị mã đơn, bàn hoặc mang đi, từng món, số lượng, giá đã lưu, thành tiền, tổng tiền, người thu và giờ thanh toán; in bằng trình duyệt |
| FR13 | Lịch sử | Lọc mã đơn, khoảng ngày và trạng thái trong phạm vi được phép; phân trang; xem chi tiết; không sửa đơn đã đóng |
| FR14 | Báo cáo | Doanh thu theo ngày hoặc khoảng ngày, số đơn đã thanh toán, giá trị đơn trung bình, top 5 món theo số lượng bán |

## 5 Quy trình và quy tắc nghiệp vụ

### 5.1 Luồng bán tại bàn

1. Staff đăng nhập, chọn bàn trống và tạo đơn.
2. Thêm món, số lượng và ghi chú. Đơn đã lưu vẫn mở được sau khi tải lại trang.
3. Màn hình pha chế hiển thị các dòng đang chờ. Nhân viên đánh dấu hoàn tất khi đồ uống đã làm xong.
4. Khách gọi thêm thì bổ sung dòng món vào cùng đơn đang mở.
5. Nhân viên kiểm tra chi tiết, xác nhận phương thức và thực hiện thanh toán.
6. Hệ thống lưu thanh toán và đóng đơn trong một giao dịch; bàn trở về trống; giao diện cho xem/in phiếu.

Mang đi sử dụng cùng quy trình nhưng không chọn bàn. Việc pha chế có thể do nhân viên đang dùng màn hình bán hàng thực hiện.

### 5.2 Trạng thái

Đơn có ba trạng thái: `Open`, `Paid`, `Cancelled`. Chỉ cho phép `Open → Paid` hoặc `Open → Cancelled`. Hai trạng thái cuối không được mở lại, chỉnh giá, sửa món hoặc xóa trong phạm vi đồ án.

Dòng món có hai trạng thái `Pending` và `Done`. Dòng Pending có thể thay đổi số lượng hoặc bỏ; dòng Done được khóa để tránh sửa đồ uống đã làm. Nếu khách gọi thêm món đã Done, tạo dòng Pending mới. Trường hợp làm sai sau khi hoàn tất được Admin hủy toàn bộ đơn và tạo lại với lý do; đây là giới hạn của bản đơn giản, chưa xử lý hoàn tiền hoặc hủy riêng món đã làm.

Thanh toán yêu cầu có ít nhất một dòng món và toàn bộ dòng đã Done. Hủy đơn được phép kể cả khi đã có món Done nhưng phải ghi lý do; hệ thống không tính chi phí hao hụt.

### 5.3 Tính tiền và bảo toàn lịch sử

- Giá bán phải lớn hơn 0. Dùng C# `decimal` và SQL `decimal(18,0)` cho VND nguyên đồng; không dùng float/double để tính tiền.
- Khi thêm một dòng món, máy chủ lấy giá hiện hành và lưu vào `UnitPriceSnapshot`, đồng thời lưu `ProductNameSnapshot`.
- Thay đổi giá hoặc tên món trong thực đơn không làm đổi các dòng đã tồn tại. Sửa số lượng một dòng Pending giữ nguyên giá đã chốt của dòng đó; thêm dòng mới lấy giá hiện hành.
- Thành tiền dòng = số lượng × giá đã lưu. Tổng đơn = tổng thành tiền các dòng hiện có. Không nhận giá hoặc tổng tiền do client tự quyết định.
- Ví dụ: 2 cà phê sữa × 30.000 + 1 trà đào × 35.000 = 95.000 đồng. Đổi giá cà phê thành 32.000 sau đó vẫn giữ tổng đơn cũ là 95.000 đồng.
- Tiền mặt: số tiền khách đưa phải ≥ tổng đơn; tiền thừa = tiền khách đưa − tổng đơn. Chuyển khoản chỉ ghi nhận sau khi nhân viên xác nhận đã nhận đủ tiền, không mô phỏng kết nối ngân hàng.
- Doanh thu lấy theo `PaidAt` của đơn Paid và số tiền thực thu đã lưu. Đơn Open và Cancelled bị loại. Top món chỉ tổng hợp chi tiết thuộc đơn Paid.
- Lọc báo cáo theo ngày giờ Việt Nam `Asia/Ho_Chi_Minh`; lưu thời gian bằng UTC trong MySQL datetime(6) và quy đổi khi lọc. Khoảng ngày gồm ngày bắt đầu và ngày kết thúc, triển khai bằng mốc đầu ngày đến trước đầu ngày kế tiếp.

### 5.4 Ràng buộc dữ liệu và thao tác đồng thời

1. Không xóa món, danh mục, bàn hoặc tài khoản đã có liên kết lịch sử; dùng cờ hoạt động. FK không được cascade xóa các đơn đã lưu.
2. Một bàn không có hai đơn Open. Dùng cột generated `OpenTableId = CASE WHEN Status = 'Open' THEN TableId ELSE NULL END` và unique index trên cột đó; kiểm tra trước trên Service để trả lỗi dễ hiểu, ràng buộc DB xử lý trường hợp hai nhân viên cùng tạo.
3. Mỗi đơn có tối đa một bản ghi thanh toán, ràng buộc unique ở `Payments.OrderId`.
4. Cập nhật đơn dùng `Version` kiểu bigint làm concurrency token, tăng sau mỗi thay đổi cho optimistic concurrency. Mọi thay đổi dòng món cũng phải cập nhật phiên bản đơn cha. Xung đột trả HTTP 409 và yêu cầu tải lại.
5. Thanh toán kiểm tra trạng thái, phiên bản đơn và số tiền trong một transaction, sau đó thêm Payment và đổi trạng thái. Hai yêu cầu đồng thời chỉ một yêu cầu được ghi; yêu cầu còn lại trả 409. Không tạo hai khoản thu.
6. Chuyển bàn cũng cần transaction; nếu bàn đích vừa bị người khác chiếm thì trả 409 và giữ nguyên đơn ở bàn cũ.
7. `Occupied` không cần lưu riêng trong bảng bàn: tính từ đơn Open để tránh lệch trạng thái bàn và đơn.

## 6 Mô hình dữ liệu đề xuất

Có 6 thực thể nghiệp vụ và một thực thể tài khoản dưới đây. Nếu dùng ASP.NET Core Identity, các bảng tài khoản, vai trò và liên kết được framework tạo thêm; không phải chỉ có đúng 7 bảng vật lý.

| Thực thể | Trường chính | Ràng buộc |
|---|---|---|
| ApplicationUser | Id, UserName, FullName, IsActive và trường Identity | UserName duy nhất; mật khẩu dùng cơ chế băm Identity; vai trò Admin/Staff |
| Category | Id, Name, IsActive | Tên bắt buộc, tối đa 100 ký tự |
| Product | Id, CategoryId, Name, Price, Description, IsAvailable, IsActive | CategoryId là FK; tên ≤100; giá >0; IsActive thể hiện còn trong thực đơn, IsAvailable thể hiện hiện có thể bán |
| CafeTable | Id, Code, Name, IsActive | Code duy nhất; tên ≤50; không lưu trạng thái có khách độc lập |
| Order | Id, Code, OrderType, TableId?, Status, CreatedById, CreatedAt, CancelledAt?, CancelledById?, CancelReason?, Version | Code duy nhất; tại bàn phải có TableId, mang đi phải null; người tạo lấy từ token |
| OrderItem | Id, OrderId, ProductId, ProductNameSnapshot, UnitPriceSnapshot, Quantity, Note, PreparationStatus | FK đến Order/Product; số lượng 1–99; ghi chú ≤200; giá >0 |
| Payment | Id, OrderId, Amount, Method, CashReceived?, ChangeAmount?, PaidById, PaidAt | OrderId duy nhất; Amount >0; tiền mặt bắt buộc CashReceived; chuyển khoản để các trường tiền mặt null |

Quan hệ: Category 1–n Product; CafeTable 1–n Order theo lịch sử; Order 1–n OrderItem; Product 1–n OrderItem; Order 1–0..1 Payment; User liên kết người tạo đơn, người hủy và người thu tiền. `PaidAt` chỉ lưu ở Payment để tránh trùng dữ liệu; truy vấn lịch sử và báo cáo join Payment theo OrderId.

Tổng tiền hiển thị của đơn Open tính từ OrderItem. Với đơn Paid, Payment.Amount là số tiền thực thu; các dòng món đã khóa dùng để đối chiếu. Một đơn Open mới có thể rỗng, nhưng không được thanh toán rỗng. Mã đơn có thể tạo từ Id, ví dụ `CF000123`, tránh chỉ dùng giờ hiện tại làm mã duy nhất.

## 7 Công nghệ và tổ chức mã nguồn

### 7.1 Bộ công nghệ đề xuất

| Thành phần | Lựa chọn | Lý do phù hợp |
|---|---|---|
| Backend | C#, ASP.NET Core Web API với Controllers, .NET 10 LTS | Cùng hệ sinh thái học phần, dễ trình bày Controller và HTTP |
| Dữ liệu | MySQL 8.0.16 trở lên | Thuận tiện với môi trường .NET và cơ sở dữ liệu quan hệ |
| Truy cập dữ liệu | EF Core cùng major với .NET, MySQL provider tương thích phiên bản EF Core, Code First và migrations | Ánh xạ quan hệ, LINQ, tạo DB và dữ liệu mẫu có thể lặp lại |
| Giao diện | HTML, CSS, Bootstrap và JavaScript `fetch` | Đủ cho màn hình nội bộ; không cần học thêm framework SPA |
| Xác thực | ASP.NET Core Identity, JWT Bearer, hai vai trò | Dùng cơ chế quản lý mật khẩu có sẵn, minh họa rõ bảo vệ API |
| Tài liệu và thử API | OpenAPI và Swagger UI, Postman nếu cần | Hai thành viên thống nhất hợp đồng API và trình diễn backend |
| Kiểm thử | xUnit cho nghiệp vụ tiền và trạng thái; kiểm thử API với DB thử riêng | Tập trung vào quy tắc có nguy cơ sai |
| Quản lý mã nguồn | Git, một repository, README hướng dẫn chạy | Chia việc và bàn giao dễ dàng |

Lựa chọn .NET 10 LTS được đối chiếu với [chính sách hỗ trợ .NET](https://dotnet.microsoft.com/en-us/platform/support/policy). Cách xây dựng ControllerBase và ApiController tham khảo [Microsoft Learn về Web API](https://learn.microsoft.com/en-us/aspnet/core/web-api/?view=aspnetcore-10.0). Trước khi khởi tạo cần thống nhất SDK mà máy hai thành viên và phòng thực hành đều chạy được; không chép nguyên phiên bản package cũ từ sách.

Đề xuất phục vụ giao diện tĩnh từ `wwwroot` của chính API để một ứng dụng chạy được cả giao diện và backend. Các thao tác nghiệp vụ trên giao diện vẫn gọi `/api/...` bằng fetch và nhận JSON. Cách này cùng origin, không cần CORS cho giao diện chính. Nếu tách frontend sang cổng khác, chỉ cho phép origin frontend cụ thể.

### 7.2 Cấu trúc vừa sức cho nhóm

```text
CoffeeShop.sln
src/CoffeeShop.Api/
  Controllers/
  Services/Interfaces/
  Services/
  DTOs/
  Models/
  Data/AppDbContext.cs
  Data/Configurations/
  Data/SeedData.cs
  Migrations/
  Middleware/
  wwwroot/
  Program.cs
tests/CoffeeShop.Tests/
```

Controller gọi Service qua Dependency Injection. Service dùng AppDbContext và xử lý tính tiền, trạng thái, quyền theo tài nguyên và transaction. DTO tạo/cập nhật tách khỏi DTO trả về; ánh xạ thủ công là đủ. Data Annotations kiểm tra dữ liệu nhập; Service kiểm tra ràng buộc nghiệp vụ.

Không bắt buộc Onion Architecture nhiều project, Generic Repository, Unit of Work tự viết, CQRS, MediatR, AutoMapper, Redis, Docker hoặc microservices. Đây là lựa chọn giảm phạm vi cho đồ án, không phải kết luận rằng các kỹ thuật trong sách không cần thiết ở hệ thống lớn. Nếu giảng viên yêu cầu Repository hoặc Onion cụ thể thì điều chỉnh cấu trúc theo tiêu chí đó.

### 7.3 Xác thực ở mức cần thiết

JWT có thời hạn ngắn, ví dụ 60 phút; hết hạn đăng nhập lại, chưa cần refresh token. Frontend giữ token trong bộ nhớ phiên và gửi Authorization Bearer; tải lại trang có thể yêu cầu đăng nhập lại trong bản đơn giản. Đăng xuất xóa token phía giao diện, không tuyên bố token đã bị thu hồi trên máy chủ. API kiểm tra IsActive ở mỗi yêu cầu đã xác thực để tài khoản bị khóa mất quyền truy cập ngay.

Không trả PasswordHash ra API, không dùng SHA-256 đơn thuần để tự lưu mật khẩu. Khóa JWT và chuỗi kết nối có thông tin nhạy cảm đặt qua User Secrets hoặc biến môi trường. Dùng HTTPS và xử lý lỗi tập trung; lỗi nội bộ không trả stack trace cho người dùng.

## 8 Hợp đồng API sơ bộ

Các đường dẫn dưới đây là hợp đồng đề xuất, chưa phải endpoint đã được lập trình. Ngoại trừ login, tất cả yêu cầu phải xác thực. Phân quyền tuân theo mục 3.

| Nhóm | Phương thức và đường dẫn | Ý nghĩa |
|---|---|---|
| Xác thực | POST /api/auth/login | Đăng nhập |
| Xác thực | GET /api/auth/me; PUT /api/auth/password | Thông tin hiện tại; đổi mật khẩu |
| Tài khoản | GET, POST /api/users; PUT /api/users/{id} | Danh sách, tạo và sửa thông tin |
| Tài khoản | PUT /api/users/{id}/active; PUT /api/users/{id}/password | Khóa/mở; Admin đặt lại mật khẩu |
| Danh mục | GET, POST /api/categories; PUT /api/categories/{id}; PUT /api/categories/{id}/active | Tra cứu, tạo, sửa, ngừng hoặc mở lại |
| Món | GET, POST /api/products; PUT /api/products/{id}; PUT /api/products/{id}/active | Tra cứu, tạo, sửa, ngừng hoặc mở lại |
| Món | PUT /api/products/{id}/availability | Bật/tắt khả dụng cho Staff và Admin |
| Bàn | GET, POST /api/tables; PUT /api/tables/{id}; PUT /api/tables/{id}/active | Danh sách kèm trạng thái suy ra; quản lý bàn |
| Đơn | GET, POST /api/orders; GET /api/orders/{id} | Lọc danh sách, tạo đơn, xem chi tiết |
| Dòng món | POST /api/orders/{id}/items | Thêm dòng món |
| Dòng món | PUT, DELETE /api/orders/{id}/items/{itemId} | Sửa hoặc bỏ dòng Pending |
| Pha chế | GET /api/preparation/items; PUT /api/orders/{id}/items/{itemId}/preparation | Danh sách chờ và đánh dấu Done |
| Bàn | POST /api/orders/{id}/transfer | Chuyển đơn sang bàn trống |
| Hủy | POST /api/orders/{id}/cancel | Admin hủy với lý do |
| Thu tiền | POST /api/orders/{id}/payment | Thanh toán toàn bộ đơn |
| Phiếu | GET /api/orders/{id}/receipt | Dữ liệu phiếu để giao diện hiển thị/in |
| Báo cáo | GET /api/reports/revenue; GET /api/reports/top-products | Lọc fromDate, toDate; dành cho Admin |

`DELETE` chỉ dùng để bỏ dòng món Pending, không xóa đơn lịch sử. Với thao tác theo itemId, phải kiểm tra item thực sự thuộc orderId trên đường dẫn.

Danh sách hỗ trợ `page`, `pageSize` với mặc định 20 và tối đa 100, trả `items`, `page`, `pageSize`, `totalCount`. Món hỗ trợ `search`, `categoryId`; đơn hỗ trợ `status`, `code`, `fromDate`, `toDate`. API tự áp phạm vi lịch sử của Staff, không để người dùng vượt quyền bằng query.

Ví dụ tạo đơn:

```json
{
  "orderType": "DineIn",
  "tableId": 3
}
```

Ví dụ thêm món:

```json
{
  "productId": 5,
  "quantity": 2,
  "note": "Ít đá",
  "expectedOrderVersion": 1
}
```

Ví dụ thanh toán tiền mặt:

```json
{
  "method": "Cash",
  "cashReceived": 100000,
  "expectedOrderVersion": 2
}
```

Các số phiên bản trên chỉ là dữ liệu minh họa; client phải lấy phiên bản mới nhất API trả về. Request không chứa giá món, tổng tiền, người tạo hay người thu. Người thao tác lấy từ token. Với DELETE dòng món, có thể truyền phiên bản đơn bằng header `If-Match`; quy ước này cần ghi trong OpenAPI.

Mã phản hồi: 200 cho đọc/cập nhật có dữ liệu trả về; 201 cho tạo; 204 cho xóa dòng thành công; 400 cho dữ liệu hoặc điều kiện nghiệp vụ không hợp lệ; 401 khi thiếu/hết hạn token; 403 khi thiếu quyền; 404 khi không tìm thấy; 409 khi xung đột trạng thái, phiên bản hoặc thanh toán trùng. Dùng ProblemDetails cho lỗi, thêm mã nghiệp vụ như `TABLE_OCCUPIED`, `ORDER_ALREADY_PAID` và thông báo tiếng Việt.

## 9 Màn hình cần xây dựng

| Màn hình | Nội dung |
|---|---|
| Đăng nhập và tài khoản | Đăng nhập, tên người dùng, đổi mật khẩu, đăng xuất |
| Bán hàng | Sơ đồ bàn dạng ô, màu trống/có khách, nút đơn mang đi, danh sách món và bộ lọc, giỏ món của đơn, tổng tạm tính |
| Chi tiết và thanh toán | Món đã gọi, ghi chú, trạng thái, chuyển bàn, thanh toán tiền mặt/chuyển khoản, xem phiếu |
| Pha chế | Dòng món Pending, mã đơn, bàn/mang đi, số lượng, ghi chú, giờ gọi và nút hoàn tất |
| Thực đơn | Danh mục, món, giá, trạng thái hoạt động và khả dụng |
| Bàn và nhân viên | Quản lý cấu hình bàn và tài khoản theo quyền Admin |
| Lịch sử đơn | Bộ lọc, phân trang, chi tiết và phiếu đã lưu |
| Báo cáo | Tổng doanh thu, số đơn, giá trị trung bình, doanh thu theo ngày và top món |

Ưu tiên dùng được trên laptop; không cần ứng dụng mobile riêng. Giao diện phải có trạng thái đang tải, thông báo lỗi, chặn bấm lặp trong khi gửi yêu cầu và xác nhận trước khi thanh toán/hủy. Khi có 409, tải lại đơn và báo dữ liệu đã thay đổi. Việc khóa nút trên giao diện không thay thế ràng buộc của backend.

## 10 Yêu cầu chất lượng và nghiệm thu

Đồ án cần chạy lại được từ mã nguồn và migrations, có seed một Admin, hai Staff, khoảng 15 món, 10 bàn và dữ liệu đơn nhiều ngày. Thông tin đăng nhập demo chỉ dùng cho môi trường học tập. README ghi SDK, cách cấu hình MySQL, tạo DB, chạy ứng dụng và thử API.

Mục tiêu nghiệm thu về hiệu năng là các thao tác thông thường phản hồi trong khoảng 2 giây với dữ liệu demo trên máy nhóm; đây là mục tiêu cần đo khi triển khai, chưa phải kết quả đã kiểm chứng. Không đặt yêu cầu chịu tải lớn. Có thể dùng sao lưu MySQL và script seed cho buổi bảo vệ.

| Mã | Tình huống nghiệm thu | Kết quả mong đợi |
|---|---|---|
| AT01 | Sai mật khẩu, token hết hạn, Staff gọi API quản lý tài khoản | Bị từ chối với mã HTTP phù hợp |
| AT02 | Tạo đơn bàn 1, gọi 2 cà phê 30.000 và 1 trà 35.000 | Đơn Open, bàn có khách, tổng 95.000 |
| AT03 | Thêm số lượng 0 hoặc món đã tắt bán | Báo lỗi, DB không có dòng sai |
| AT04 | Đổi giá món sau khi đã gọi | Dòng cũ giữ giá; dòng mới lấy giá mới |
| AT05 | Sửa dòng Done hoặc sửa đơn Paid/Cancelled | Bị từ chối |
| AT06 | Chuyển sang bàn trống rồi thử chuyển vào bàn đang có khách | Lần đầu thành công; lần sau không làm thay đổi đơn |
| AT07 | Thanh toán khi còn Pending hoặc tiền mặt không đủ | Báo lỗi, đơn vẫn Open, chưa có Payment |
| AT08 | Thanh toán đơn 95.000 bằng 100.000 sau khi hoàn tất món | Thực thu 95.000, tiền thừa 5.000, Paid, bàn trống |
| AT09 | Gửi hai yêu cầu thanh toán đồng thời trên DB MySQL thử | Chỉ một Payment, chỉ một lần tính doanh thu |
| AT10 | Hai nhân viên đồng thời tạo đơn cùng bàn hoặc sửa cùng đơn | Một thao tác thành công; thao tác xung đột trả 409 |
| AT11 | Admin hủy đơn với lý do | Giữ lịch sử, giải phóng bàn, doanh thu không tăng |
| AT12 | Ngừng sử dụng món hoặc tài khoản đã có đơn | Không mất dữ liệu lịch sử và phiếu vẫn xem được |
| AT13 | Báo cáo gồm một đơn Paid 95.000, một Open và một Cancelled | Doanh thu 95.000, số đơn bán 1; kiểm tra thêm đơn gần mốc đổi ngày |
| AT14 | Khóa tài khoản Staff trong khi token còn hạn | Yêu cầu tiếp theo bị từ chối |

Unit test tập trung tính tổng/tiền thừa, trạng thái và giữ giá. Các ràng buộc unique, transaction và concurrency cần kiểm thử tích hợp với MySQL thử riêng; không dùng EF InMemory để kết luận rằng ràng buộc SQL đã đúng.

## 11 Chia việc và lộ trình

Đề xuất 4 tuần nếu nhóm đã biết C# và SQL cơ bản; cần điều chỉnh theo lịch nộp thực tế.

| Giai đoạn | Thành viên 1 | Thành viên 2 | Mốc chung |
|---|---|---|---|
| Tuần 1 | Khởi tạo API, EF Core, Identity, schema và migrations | Giao diện khung, đăng nhập, sơ đồ bàn; cùng chốt DTO | Đăng nhập và gọi API từ giao diện được |
| Tuần 2 | Service/API đơn hàng, giá chốt, dòng món, chuyển bàn | UI thực đơn, bàn, tài khoản và màn hình bán hàng | Tạo đơn và gọi món hoàn chỉnh |
| Tuần 3 | Thanh toán, transaction, concurrency, báo cáo | UI pha chế, thanh toán, phiếu, lịch sử và báo cáo | Luồng bán hàng chạy từ đầu đến cuối |
| Tuần 4 | Kiểm thử nghiệp vụ/API, xử lý lỗi | Kiểm thử giao diện, seed, README và nội dung báo cáo | Hai người chạy thử, sửa lỗi và tập bảo vệ |

Hai thành viên cùng thiết kế schema và hợp đồng API trước khi tách việc, cùng review phần thanh toán và hiểu được toàn bộ luồng dữ liệu. Người phụ trách giao diện vẫn cần chạy và đọc API, tránh mỗi người chỉ hiểu một nửa đồ án.

Thứ tự ưu tiên khi thiếu thời gian: hoàn thành đăng nhập → thực đơn/bàn → tạo và cập nhật đơn → thanh toán → lịch sử → báo cáo cơ bản. Sau đó hoàn thiện pha chế, chuyển bàn và giao diện. Chưa thêm các tính năng ngoài phạm vi khi luồng chính còn lỗi.

## 12 Kịch bản bảo vệ và hồ sơ bàn giao

Kịch bản demo: Admin tạo món và giá; Staff đăng nhập, chọn bàn và gọi món; mở màn hình pha chế để hoàn tất; khách gọi thêm; chuyển bàn; thanh toán và in phiếu; Admin xem doanh thu. Sau đó thử một yêu cầu vượt quyền và một lần thanh toán lại để chứng minh API thực thi ràng buộc.

Hồ sơ nên gồm mã nguồn, migrations, seed, README, OpenAPI, danh sách tình huống kiểm thử, báo cáo phân tích thiết kế và slide bảo vệ. Báo cáo có thể dùng các mục của đặc tả này để xây dựng use case, sơ đồ hoạt động bán hàng, ERD và mô tả API.

Định hướng triển khai đã chốt cho phạm vi đề xuất: một API phân lớp đơn giản, giao diện web gọi JSON, MySQL và EF Core, hai vai trò, luồng bán hàng có trạng thái rõ ràng và dữ liệu thanh toán nhất quán. Kho và các nghiệp vụ mở rộng được đưa vào hướng phát triển.
