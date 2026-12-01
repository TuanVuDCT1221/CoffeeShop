# Đặc tả hệ thống quản lý quán cà phê

**Phiên bản 2.0 · 24/11/2026 · Đồ án môn .NET**

## 1. Mục tiêu và kiến trúc

Hệ thống có ba khu vực web dùng chung dữ liệu. Khách hàng đặt món online. Nhân viên phục vụ, pha chế và thu ngân dùng chung POS theo quyền. Quản lý thiết lập bán hàng, công thức, kho, ca và đối soát.

| Mục | Thiết kế |
|---|---|
| Backend | ASP.NET Core Web API .NET 10, controller, EF Core với provider tương thích MySQL và EF Core 10, SignalR, OpenAPI |
| Frontend | HTML/CSS/JavaScript gọi API qua fetch. Ba khu vực /, /pos, /admin. Pha chế nằm trong POS |
| Solution | CoffeeShop.Api nhận DTO và policy, Application điều phối use case và transaction, Domain giữ quy tắc, Infrastructure quản lý EF Core/file ảnh/worker, Tests kiểm thử |
| Hạ tầng | Modular monolith, một quán và một kho. Một server trên LAN khi trình diễn. Khách ngoài LAN cần miền HTTPS công khai qua reverse proxy cho web/API. MySQL chỉ truy cập nội bộ |
| Dữ liệu | MySQL 8.0.16+, InnoDB, VND, lưu UTC và hiển thị Asia/Ho_Chi_Minh. Schema mới coffee_shop_webapi |
| Bán hàng | Tại bàn, mang đi tại quầy, online đến lấy hoặc giao nội bộ theo vùng và phí cố định. Tiền mặt hoặc QR đối soát thủ công |
| Ranh giới | In qua trình duyệt, phiếu thanh toán mô phỏng. Ví điện tử, đa chi nhánh, tích điểm, đánh giá, gộp đơn và kết nối đối tác giao hàng để mở rộng |

Tài liệu đồ án cũ dùng Razor Pages. Phiên bản này chuyển sang Web API theo yêu cầu hiện tại và kế thừa ERD/SQL MySQL của đồ án. Biểu mẫu BB_DoAn_ChucNangtheoDSDK.docx mô tả ClothesStore với .NET 10, JWT và SQL Server. Đặc tả này áp dụng hai ràng buộc đầu và giữ MySQL cho quán cà phê. Nếu giảng viên xác nhận SQL Server là điều kiện bắt buộc chung, đổi provider, DDL, seed và test tích hợp trước khi chốt nền tảng.

![Sơ đồ ngữ cảnh](diagrams/01_context.png)

## 2. Tài khoản và quyền

| Vai trò | Quyền |
|---|---|
| Khách chưa đăng nhập | Đọc menu, đăng ký, đăng nhập |
| Khách đã đăng nhập | Giỏ, địa chỉ, hồ sơ, tạo đơn, hủy đơn đang chờ và xem đúng đơn của mình |
| Phục vụ | Gọi món, chuyển bàn, gửi pha chế, xử lý đơn online, bàn giao và cập nhật giao |
| Thu ngân | Quyền tác nghiệp như phục vụ, thêm mở/chốt ca, tách phiếu, thu, thu chi và in |
| Pha chế | Xem phiếu và cập nhật bắt đầu/sẵn sàng; không xem địa chỉ hay giao dịch tiền |
| Quản lý và quản trị | Quyền tác nghiệp, danh mục, kho, nhân viên, khách, QR, báo cáo, duyệt hủy và hoàn |

JWT khách và nhân viên có loại chủ thể riêng, hạn 60 phút. API xác thực trạng thái tài khoản và permission theo mỗi request. Frontend chỉ hiển thị nút được phép, API luôn kiểm quyền. Giữ token trong bộ nhớ trang, yêu cầu đăng nhập lại khi mất phiên. Dùng PasswordHasher, bootstrap quản trị từ secret môi trường một lần. Khóa tài khoản đã phát sinh giao dịch và giữ lịch sử. Khách thử đọc đơn/địa chỉ của người khác nhận 404.

## 3. Yêu cầu giao diện khách hàng

| Mã | Màn hình | Dữ liệu và tiêu chí chấp nhận |
|---|---|---|
| WEB-01 | Menu /menu | Danh mục, ảnh, tên, giá từ, trạng thái còn/hết, tìm theo tên, lọc danh mục và phân trang. Chỉ hiện món cho kênh online; ẩn nút thêm khi hết |
| WEB-02 | Chi tiết món | Chọn một size, tùy chọn đường/đá, topping, số lượng 1–99, ghi chú tối đa 500 ký tự. Nhóm bắt buộc phải đủ số lựa chọn, kiểm min/max và danh sách option hợp lệ tại server |
| WEB-03 | Giỏ /cart | Thêm/sửa/xóa dòng, xóa giỏ. Gộp dòng khi trùng size, tập option, số phần option và ghi chú đã chuẩn hóa. Hiển thị giá, phụ thu, tiền dòng và tạm tính. Kiểm lại giá và tồn khi đặt |
| WEB-04 | Checkout /checkout | Tên, số điện thoại, đến lấy hoặc giao nội bộ, địa chỉ cũ/mới, vùng giao và giờ mong muốn, mã giảm, tiền mặt hoặc QR. Hiện phí giao và tổng tiền trước đặt. Lỗi giá đổi buộc xác nhận lại |
| WEB-05 | Đơn của tôi /account/orders | Chi tiết món, lịch sử, trạng thái nhận đơn, pha chế, giao nhận, thu và hoàn. Cho hủy khi PENDING. Đơn QR hiện số tiền, ảnh QR và mã đơn sau khi được nhận. Khách tự nhập số tiền khi quét |
| WEB-06 | Hồ sơ /account | Sửa họ tên và điện thoại, đổi mật khẩu, quản lý địa chỉ và lịch sử. Thay địa chỉ cá nhân không làm đổi địa chỉ đã chốt trên đơn |

Trên điện thoại giữ nút giỏ ở cuối màn, dùng một form cấu hình cho mỗi món. Mỗi lỗi gắn với món hoặc trường gây lỗi. Sau khi gửi checkout, khóa nút đến khi có kết quả và chuyển sang chi tiết đơn. Mở lại trang đọc dữ liệu thật từ API.

## 4. Yêu cầu giao diện nhân viên

| Mã | Màn hình | Dữ liệu và hành vi |
|---|---|---|
| POS-01 | Sơ đồ bàn /pos/tables | Lọc khu vực, số ghế, thời gian mở, tạm tính. Trạng thái trống/đang phục vụ/chờ thanh toán/bị khóa được suy ra từ cấu hình và đơn đang mở. Hai máy mở cùng bàn chỉ một máy thành công |
| POS-02 | Order /pos/orders/{id} | Tìm món nhanh, chọn size, đường, đá, topping và ghi chú. Sửa/xóa lượng chưa gửi. Gửi phần chưa gửi tới đúng quầy và xem trước phiếu với số phiếu, bàn/kênh, giờ, từng tùy chọn |
| POS-03 | Chuyển bàn, hủy | Chuyển tới bàn trống, giữ order ID và lưu audit. Hủy nháp trực tiếp. Món đã gửi cần quản lý duyệt, phân biệt hoàn kho và hao hụt |
| POS-04 | Đơn online /pos/online | Badge PENDING, thông báo tức thời và âm thanh khi đã bật. Danh sách theo thứ tự đến, xem người nhận, địa chỉ, phí và thanh toán. Nhận hoặc từ chối kèm lý do. Nếu hai máy nhận cùng lúc chỉ một được xác nhận |
| POS-05 | Pha chế /pos/kitchen | Cột Chờ pha, Đang pha, Sẵn sàng. Theo từng dòng phiếu, hiển thị mã đơn/bàn, món, số lượng, ghi chú và lựa chọn. Phục vụ ghi bàn giao |
| POS-06 | Thu ngân /pos/bills/{id} | Tách theo số lượng từng món trước khi thu, một hoặc nhiều khoản thu, tiền phải thu/tiền nhận/tiền thối. Xem trước, in và in lại phiếu |
| POS-07 | Giao nhận | Pickup bàn giao khi pha xong và đủ tiền. Delivery nhập tên người giao, mã theo dõi nếu có, cập nhật đang giao/thành công/thất bại. COD đối soát thực nhận trước khi hoàn tất |
| POS-08 | Ca /pos/shift | Mở ca với tiền đầu ca, thu chi có lý do, chốt theo tiền thực đếm. Xem tiền mặt và chuyển khoản riêng |

Desktop bố trí khu vực/bàn, thực đơn và chi tiết đơn thành ba vùng. Tablet dùng cột chi tiết hoặc ngăn kéo. Hiện nhãn trạng thái kèm màu. Khi mất kết nối, khóa thao tác ghi và nạp lại dữ liệu/phiên bản khi kết nối phục hồi.

## 5. Yêu cầu giao diện quản lý

| Mã | Mục | Dữ liệu, thao tác và điều kiện |
|---|---|---|
| ADM-01 | Tổng quan | Đơn mới/chờ, giá trị đơn hoàn tất, thu/hoàn, món bán chạy, tồn dưới ngưỡng, ca lệch |
| ADM-02 | Thực đơn | CRUD danh mục/món/size/giá/ảnh/quầy pha/nhóm option; min/max, thứ tự, gắn nhóm cho món; ẩn online hoặc ngừng bán. Giữ lịch sử món đã bán |
| ADM-03 | Công thức | Định lượng theo size, tùy chọn tăng/giảm, xuất bản phiên bản, mẻ sơ chế đầu vào/đầu ra; xem giá vốn và khả năng bán |
| ADM-04 | Nguyên liệu và nhà cung cấp | Mã, đơn vị gốc, quy cách nhập, ngưỡng tồn, nhà cung cấp/liên hệ, xem sổ kho |
| ADM-05 | Chứng từ kho | Nháp và ghi sổ nhập, kiểm kê, xuất hủy/điều chỉnh, ghi sản lượng mẻ và người duyệt |
| ADM-06 | Đơn và tiền | Lọc theo mã/ngày/kênh/trạng thái; xem snapshot, phiếu pha, thu, hoàn; duyệt hủy/hoàn có lý do |
| ADM-07 | Cửa hàng | Khu vực bàn/ghế, khóa bàn trống, quầy pha, bật/tắt online, vùng/phí giao, ngân hàng và ảnh QR |
| ADM-08 | Nhân viên và khách | Tìm kiếm, tạo tài khoản nhân viên, gán quyền, khóa/reset mật khẩu; xem hồ sơ và lịch sử khách, khóa khi cần |
| ADM-09 | Ưu đãi | Mã duy nhất, số tiền/phần trăm, khoảng thời gian, tiền hàng tối thiểu, trần giảm, bật/tắt. Mỗi đơn online tối đa một mã |
| ADM-10 | Báo cáo | Lọc ngày/ca/kênh/món/phương thức; xem bán hàng, giá vốn, tồn/nhập/xuất, hao hụt, tiền ca và audit. Xuất CSV UTF-8 |

Dùng thanh điều hướng trái và bộ lọc ngay trên bảng. Form dùng nhãn thống nhất, có lỗi cạnh trường. Hình ảnh PNG/JPG/WebP tối đa 5 MB, xác minh nội dung, đổi tên và lưu ngoài thư mục thực thi. Ảnh QR thay mới dùng đường dẫn mới hoặc phiên bản riêng để truy được bản gốc của giao dịch.

## 6. Đơn online, pha chế và vòng đời

![Luồng đặt hàng online và xử lý tại POS](diagrams/02_online.png)

1. Checkout khóa giỏ, kiểm phiên bản, tính lại giá, mã ưu đãi, phí giao và nhu cầu kho theo cấu hình hiện tại. Nếu thành công, transaction tạo PENDING, chụp giá/tên/địa chỉ, lưu lịch sử và outbox, ghi idempotency rồi dọn giỏ. Kho chưa đổi. Khách được hủy hoặc worker cho hết hạn sau 20 phút. Thất bại giữ giỏ.
2. Worker đọc outbox sau commit, phát OnlineOrderCreated vào nhóm POS đã xác thực. Payload gồm eventId, orderId, orderNo, status và occurredAt. POS lấy chi tiết bằng API và chống lặp theo eventId. Khi kết nối lại, tải danh sách còn chờ. Polling 30 giây là dự phòng khi hub gián đoạn. Worker retry theo backoff.
3. Nhân viên nhận đơn, kiểm địa chỉ thuộc vùng và ca đang mở. Trong cùng transaction khóa đơn và tồn, kiểm lại công thức/tồn, ghi người nhận/ca, tạo phiếu theo quầy, xuất kho và chuyển OPEN. Chỉ một lần nhận thắng. Nếu thiếu tồn, trả 409 và giữ PENDING để nhân viên liên hệ hoặc từ chối. Đơn giữ giá lúc checkout. Thay món sau đặt bằng hủy và đặt lại.
4. POS tại quán bắt đầu OPEN. Mỗi lần gửi tạo phiếu cho lượng chưa gửi đúng quầy. Dòng pha dùng QUEUED → IN_PROGRESS → READY → HANDED_OVER. Khi tất cả món hiệu lực đã pha xong, đơn chuyển READY. POS thêm món trước khi khóa bill thì quay OPEN.
5. Pickup chỉ hoàn tất khi đã bàn giao và đủ tiền. Tại bàn hoặc mua mang đi cũng phải đủ hai điều kiện. Delivery từ READY chuyển OUT_FOR_DELIVERY. QR phải đã thu đủ trước xuất giao. COD ghi xác nhận tiền và hoàn tất cùng transaction. Giao thất bại chuyển DELIVERY_FAILED, có thể giao lại hoặc quản lý hủy và xử lý hoàn.

| Trạng thái đơn | Chuyển hợp lệ |
|---|---|
| PENDING | OPEN, CANCELLED, REJECTED, EXPIRED |
| OPEN | READY, CANCELLED |
| READY | OPEN (POS thêm món), OUT_FOR_DELIVERY (delivery), COMPLETED, CANCELLED |
| OUT_FOR_DELIVERY | COMPLETED hoặc DELIVERY_FAILED |
| DELIVERY_FAILED | OUT_FOR_DELIVERY hoặc CANCELLED |
| COMPLETED | Giữ trạng thái; khoản hoàn lưu riêng |
| CANCELLED, REJECTED, EXPIRED | Kết thúc |

Hủy hết một dòng phiếu đánh dấu VOIDED. Hủy một phần tăng voided_quantity và giữ trạng thái phần còn hiệu lực. Chỉ hoàn nguyên liệu khi dòng còn QUEUED và quản lý xác nhận nguyên liệu chưa sử dụng. Đã bắt đầu pha hoặc đã dùng nguyên liệu thì ghi WASTE, giữ bút toán xuất. Khóa dòng phiếu để thao tác bắt đầu pha và duyệt hoàn kho loại trừ nhau.

## 7. Kho, đơn vị và công thức

![Luồng ghi sổ kho](diagrams/03_stock.png)

| Nghiệp vụ | Đầu vào | Đầu ra và ràng buộc |
|---|---|---|
| Khai báo | Mã, loại, tên, đơn vị gốc, mức cảnh báo | Sữa tính ML, cà phê G, chai/ly PCS. Khóa đơn vị gốc khi có lịch sử |
| Quy đổi | Số nhập, đơn vị hoặc quy cách của nguyên liệu | 1 KG = 1.000 G, 1 L = 1.000 ML, 1 thùng theo số chai quy định. Không quy đổi G sang ML. Snapshot hệ số trên phiếu |
| Nhập kho | Nhà cung cấp, chứng từ, quy cách, số kiện, thành tiền từng dòng | Lượng cơ sở, đơn giá cơ sở, RECEIPT dương. Phiếu DRAFT chưa thay tồn; POSTED chỉ ghi một lần |
| Công thức bán | Size, nguyên liệu, lượng/ly, phiên bản, topping/đường/đá | Một suất thành phẩm tại thời điểm bán. Mỗi size có tối đa một công thức hoạt động. Món đóng chai dùng 1 PCS/chai |
| Mẻ sơ chế | Công thức, hệ số mẻ, đầu vào thực cân/đong, sản lượng thực | PREP_ISSUE âm cho đầu vào và PREP_RECEIPT dương cho bán thành phẩm. Đầu vào loại RAW, đầu ra PREPARED |
| Kiểm kê | Số hệ thống, phiên bản tồn, thực đếm, người đếm/duyệt | Chênh lệch thực − sổ, COUNT_ADJUSTMENT nếu khác 0. Tồn đổi giữa lúc đếm và duyệt thì trả 409 để kiểm lại |
| Điều chỉnh/xuất hủy | Nguyên liệu, lượng có dấu, lý do, người duyệt | ADJUSTMENT, tồn mới không âm và lịch sử kiểm tra được |
| Gửi pha chế | Dòng phiếu, số suất, định mức và lựa chọn | SALE_ISSUE theo nguyên liệu đã gộp. Lưu ID công thức, lượng và giá vốn snapshot. Thiếu một nguyên liệu rollback toàn bộ |
| Hủy trước pha | Dòng phiếu gốc, số suất, lý do, người duyệt | SALE_RETURN theo lượng xuất gốc, trỏ bút toán xuất. Tổng hoàn không vượt lượng đã xuất |

**Latte M.** Một ly dùng 18 g cà phê, 180 ml sữa, 10 ml syrup, 100 g đá. Không đường trừ 10 ml syrup, không đá trừ 100 g đá, mỗi phần trân châu thêm 30 g trân châu chín. Hai ly không đường, đá bình thường, một phần trân châu mỗi ly trừ 36 g cà phê, 360 ml sữa, 200 g đá và 60 g trân châu. Syrup bằng 0 nên không tạo bút toán. Giá 2 × (45.000 + 8.000) = 106.000 đ. Hủy một ly chưa pha hoàn đúng một nửa lượng đã xuất.

**Mẻ trân châu.** Công thức 500 g trân châu khô và 1.000 ml nước cho 800 g kỳ vọng. Thực cân 760 g thì kho nhận 760 g. Nếu tiền nguyên liệu đã dùng 33.000 đ thì giá vốn mẻ khoảng 43,421053 đ/g. Khi bán, topping chỉ trừ trân châu chín, vì đầu vào đã được trừ ở mẻ.

- Định mức từng nguyên liệu = số suất × (định mức size + tổng delta option × số phần option trên mỗi suất). Gộp tất cả dòng theo ingredient ID khi kiểm đủ kho. Từ chối tổ hợp làm kết quả âm, bỏ lượng bằng 0.
- Dùng decimal cho toàn bộ số đo. Làm tròn lượng đến 3 chữ số thập phân ở biên ghi sổ theo midpoint away from zero. PCS yêu cầu số nguyên. Hoàn nhiều lần tính tỷ lệ theo lượng đã xuất gốc, lần cuối lấy phần còn lại.
- Giá bình quân mới = (tồn cũ × giá cũ + tiền nhập) / tồn mới. Xuất theo giá hiện hành; hoàn dùng giá lúc xuất và cập nhật bình quân. Chi phí bán lấy từ ledger sale issue/return. Hao hụt theo lượng hủy đã xuất nhưng không hoàn. Tiền báo cáo làm tròn VND ở tổng hiển thị.
- Cập nhật current_stock và row_version cùng ledger trong transaction, khóa nguyên liệu theo ID tăng. Ledger chỉ thêm bút toán. Nguồn RECEIPT/COUNT dùng ID phiếu + ID dòng. ADJUSTMENT dùng ID phiếu cho cả hai. PREP_IN/PREP_OUT dùng ID mẻ + ID nguyên liệu. SALE_SEND dùng ID phiếu + ID dòng phiếu. SALE_VOID dùng ID void + ID dòng phiếu.
- Khi xuất bản công thức, kiểm có ít nhất một nguyên liệu, mọi đơn vị khớp và lựa chọn không làm âm định mức. Đổi delta áp dụng với phiếu gửi mới, có audit. Lần hoàn sử dụng ledger gốc. Không cho bán biến thể chưa có công thức. Màn hình ước tính theo tồn hiện tại và server kiểm lại khi gửi phiếu.

## 8. Hóa đơn, thu tiền và ca

- Tiền dòng = số suất × (giá size + tổng phụ thu × số phần trên mỗi suất). Tiền hàng tính các dòng còn hiệu lực. Ưu đãi làm tròn VND, giới hạn bằng tiền hàng, không áp vào phí giao. Tổng = tiền hàng − giảm giá + phí.
- Tách hóa đơn bằng phân bổ số lượng trên các bill liên kết cùng đơn. Ví dụ 3 ly cùng dòng tách 1 + 2. Tổng phân bổ phải đúng lượng còn hiệu lực; không nhân bản món hay phiếu pha. Chỉ tách trước lần thu đầu, khóa chỉnh món khi đã lập phiếu. Có thể hủy toàn bộ phiếu chưa thu để mở lại. Phân bổ giảm theo tỷ trọng tiền hàng, phần làm tròn cuối cùng dồn vào phiếu cuối. Đơn online dùng một phiếu.
- Thu ngân khóa bill, tính số còn phải thu, không nhận vượt. Tiền mặt ghi tiền khách đưa và tiền thối. QR hiển thị ảnh, số tiền và gợi ý mã đơn. Khách quét và nhập số tiền. Thu ngân kiểm tra trên app ngân hàng, nhập mã giao dịch, xác nhận đúng tổng. Một mã giao dịch theo tài khoản chỉ sử dụng một lần.
- Phiếu đủ thu chuyển PAID. Phiếu tổng 0 cũng chuyển PAID mà không ghi payment 0. Trạng thái thu được suy từ tổng đã xác nhận và tổng hoàn. Quản lý hoàn theo khoản thu gốc, tổng hoàn không vượt tiền đã thu. QR hoàn ngoài ứng dụng và ghi mã đối soát. Hủy đơn đã thu yêu cầu hoàn đủ và xử lý các dòng phiếu trước khi đóng.
- Bàn chỉ nhả lúc COMPLETED/CANCELLED. Thanh toán và giao món là hai điều kiện độc lập. Bill in gồm mã, giờ, kênh/bàn, món và lựa chọn, giá giảm, tiền thu và dòng hoàn.
- Một ca OPEN. Giao dịch tiền và hoàn ghi theo ca đang mở lúc thực hiện. Đơn dở từ ca trước vẫn tiếp tục, giữ ca tiếp nhận ban đầu. Khóa hàng ca khi chốt và khi thu/hoàn. Tiền kỳ vọng = đầu ca + thu CASH − hoàn CASH + thu ngoài − chi ngoài. Lệch = thực đếm − kỳ vọng.
- Báo cáo tách giá trị đơn hoàn tất theo completed_at, tiền thực thu/hoàn theo paid_at/refunded_at và giá vốn/hao hụt theo thời điểm ghi sổ. Khi lọc ngày dùng khoảng UTC nửa mở quy đổi từ giờ Việt Nam. Số bán chạy tính lượng giao thành công, loại lượng hủy.

## 9. API và dữ liệu

Tất cả endpoint REST có tiền tố /api/v1. Endpoint quản trị danh sách mặc định 20 dòng, tối đa 100, trả items,total,page,pageSize. DTO thời gian ISO 8601 UTC, tiền VND dạng số nguyên. Lỗi ProblemDetails có code,traceId,errors. Dùng 400 cho DTO sai, 401 hết phiên, 403 thiếu quyền, 404 không tìm thấy/khác chủ, 409 khi giá, trạng thái, tồn, phiên bản hoặc idempotency xung đột.

| Nhóm | Endpoint và kết quả |
|---|---|
| Auth | POST /auth/customer/register, /auth/customer/login, /auth/staff/login. GET /me, PATCH /me/profile, POST /me/change-password |
| Menu | GET /menu/categories, /menu/products, /menu/products/{id}, /delivery-zones. Biến thể, giá, option và khả dụng |
| Địa chỉ | GET/POST /me/addresses và PATCH/DELETE /me/addresses/{id} |
| Giỏ | GET /cart, POST/DELETE /cart/items, PATCH/DELETE /cart/items/{id}, POST /cart/quote. Trả cartVersion và tổng dự kiến |
| Online khách | POST /online/orders, GET /me/orders và /me/orders/{id}, POST /me/orders/{id}/cancel |
| POS bàn/món | GET /pos/areas, /pos/tables và /pos/orders/{id}. POST /pos/orders; POST hành động move-table, send, complete, cancel dưới /pos/orders/{id}. POST/PATCH/DELETE dòng qua /pos/orders/{id}/items |
| POS online | GET /pos/online/orders và /pos/online/orders/{id}. POST accept, reject, dispatch, delivery-failed, complete, cancel dưới đường dẫn đơn |
| Pha chế | GET /kitchen/tickets; POST start, ready, handover, void dưới /kitchen/items/{id} |
| Thu và hoàn | POST /pos/orders/{id}/bills; GET /pos/bills/{id}; POST /pos/bills/{id}/payments; POST /pos/payments/{id}/refunds; POST /pos/orders/{id}/void-unpaid-bills |
| Ca | GET /pos/shifts/current; POST /pos/shifts; POST close và cash-movements dưới /pos/shifts/{id} |
| Quản trị danh mục | GET/POST /admin/{resource} và GET/PATCH/DELETE /admin/{resource}/{id} cho categories, products, variants, option-groups, options, areas, tables, stations, bank-accounts, delivery-zones, promotions, suppliers, staff |
| Kho | GET/POST /admin/{resource} với ingredients, recipes, prep-recipes, stock-receipts, stock-counts, prep-batches, stock-adjustments. GET/PATCH /{id} cho bản nháp; POST /{id}/publish cho công thức, /{id}/post cho nhập/kiểm kê |
| Quản trị khác | PATCH /admin/store, PUT /admin/bank-accounts/{id}/qr, GET /admin/orders, /admin/payments, /admin/customers, /admin/customers/{id}, /admin/inventory-ledger, /admin/reports/{type}, /admin/audit; PATCH /admin/customers/{id} |
| SignalR | /hubs/store. OnlineOrderCreated, OrderChanged, KitchenTicketChanged, TableChanged, MenuAvailabilityChanged. Server gán nhóm dựa trên quyền |

**Hợp đồng đặt món.** POST /online/orders nhận cartVersion, orderType PICKUP/DELIVERY, recipientName, phone, addressId hoặc addressText, deliveryZoneId nếu giao, requestedAt tùy chọn, paymentMethod CASH/QR, promotionCode và expectedGrandTotal. Dòng món lấy từ giỏ; server kiểm địa chỉ thuộc khách hoặc snapshot địa chỉ mới. Trả 201 với id, orderNo, status, subtotal, discountTotal, deliveryFee, grandTotal, version, expiresAt. Ví dụ tiền hàng 106.000 đ, giảm 10.600 đ, phí 15.000 đ, tổng 110.400 đ. Với QR phải có tài khoản đang hoạt động khi chốt đơn.

**Các command chính.** Send nhận version và danh sách lineId, quantity, trả ticketIds và trạng thái. Accept nhận version, trả đơn và phiếu phát sinh. Tách bill nhận version và mảng bill, mỗi bill có lineId/quantity. Payment nhận billId ở URL, method, amount, receivedCash hoặc bankAccountId/bankReference; trả tiền còn phải thu, tiền thối và trạng thái. Void nhận quantity/reason/disposition. Mẻ sơ chế nhận prepRecipeId, multiplier, danh sách ingredientId/actualQty và actualOutputQty. Dữ liệu ghi nhận người thao tác lấy từ token.

**Đồng thời.** Sửa aggregate gửi version hoặc If-Match. Các command checkout, mở/chuyển bàn, accept, send, thu/hoàn và ghi sổ dùng Idempotency-Key. Scope chứa chủ thể/đường dẫn. Lưu request hash và kết quả cùng transaction nghiệp vụ. Gửi lại cùng key/hash trả response cũ. Cùng key khác hash trả 409. Khóa nhất quán, retry deadlock có giới hạn với cùng key. Khi đụng khóa unique, đọc kết quả đã commit trước khi trả lại.

![ERD lõi bán hàng](diagrams/04_sales_core.png)

![ERD lõi kho](diagrams/05_stock_core.png)

| Module | Bảng chính | Trách nhiệm |
|---|---|---|
| Cửa hàng và quyền | stores, users, roles, permissions, areas, dining_tables, stations, bank_accounts | Cấu hình và tác nghiệp |
| Khách và thực đơn | customers, customer_addresses, carts, cart_items, products, product_variants, modifier_groups, modifier_options, promotions, delivery_zones | Lựa chọn và dữ liệu trước bán |
| Bán hàng | orders, online_order_details, order_status_history, order_items, order_item_modifiers, discounts, bills, bill_items, payments, refunds | Snapshot, phân bổ, thu/hoàn |
| Pha chế và ca | kitchen_tickets, kitchen_ticket_items, kitchen_item_voids, shifts, cash_movements | Phiếu theo đợt, hủy và đối soát |
| Kho | units, ingredients, ingredient_packages, recipes, variant_option_ingredients, stock_receipts, stock_counts, prep_recipes, prep_batches, inventory_transactions | Định lượng, chứng từ và sổ kho |
| Hạ tầng | outbox_messages, idempotency_records, audit_logs | Thông báo hậu commit, chống lặp, audit |

DDL áp PK/FK, unique, điều kiện số lượng, số tiền, tồn và duy nhất một ca/bàn/công thức hoạt động. API thực thi điều kiện liên bảng như tổng bill, quan hệ cùng quán, giới hạn hoàn, loại đơn vị và trạng thái. Xem Tu_dien_du_lieu.md và ERD đầy đủ theo module trong diagrams.

## 10. Nghiệm thu và bàn giao

| Mã | Thao tác | Đạt khi |
|---|---|---|
| UAT-01 | Chọn Latte M/L và thử option ngoài nhóm | Giá đúng, thiếu hoặc sai lựa chọn trả 400 |
| UAT-02 | Đặt đơn, nhấn lặp và quan sát hai POS | Một đơn, giỏ dọn một lần, cả hai POS hiện đơn, tồn chưa đổi |
| UAT-03 | Đơn topping thiếu rồi hai nhân viên nhận đồng thời | Thiếu trả 409; sau bổ sung tồn chỉ một lần tạo phiếu/xuất |
| UAT-04 | Cắt SignalR rồi kết nối lại | Nạp lại PENDING và không nhân đôi thẻ |
| UAT-05 | Hai máy mở A01 rồi chuyển sang A02 | Một đơn hợp lệ và lịch sử chuyển bàn được lưu |
| UAT-06 | Gửi ba ly, gửi thêm một, tách 1 + 3 | Lần gửi sau chỉ một ly, tách không phát phiếu và tổng bill đúng |
| UAT-07 | Hủy một ly QUEUED, rồi hủy ly đang pha | Một lượt hoàn theo ledger, lượt sau WASTE, retry không lệch kho |
| UAT-08 | Ghi QR trùng mã, hoàn một phần | Chặn trùng, giới hạn hoàn theo lần thu gốc |
| UAT-09 | Nhập 3 hộp 1 L, nấu mẻ 760 g, duyệt kiểm kê stale | Nhập 3.000 ml, output 760 g, stale trả 409, đối chiếu tồn lệch 0 |
| UAT-10 | Giao COD thành công và giao thất bại | Thu tiền đúng ca, có lý do thất bại và cho giao lại |
| UAT-11 | Thu khi chốt ca, khách đọc đơn người khác | Một trạng thái quỹ nhất quán, request chéo trả 404 |
| UAT-12 | Hủy PENDING, hết hạn, đổi giá sau bán | Tồn không đổi và lịch sử giữ nguyên giá |
| UAT-13 | Thu đủ nhưng chưa pha/bàn giao | Không thể đóng đơn cho tới khi bàn giao hợp lệ |

Mục tiêu demo LAN với 10 thiết bị: API tác nghiệp thông thường p95 dưới 800 ms, thông báo online dưới 3 giây khi SignalR ổn định. Dùng HTTPS, secret ngoài source, cảnh báo mất kết nối, giới hạn số request đăng nhập và checkout. Audit lưu người thao tác, hành động, dữ liệu trước/sau, lý do, thời gian; log loại token, mật khẩu và che số điện thoại. Sao lưu DB và tệp ảnh, thử khôi phục lên DB khác. Kiểm thử công thức/giá và trạng thái bằng unit test, transaction bằng MySQL thật, luồng UI trên hai trình duyệt.

Trình tự triển khai: (1) kết nối DB, auth và menu; (2) thực đơn, kho cơ sở và công thức; (3) POS bàn, pha chế, tách/thu; (4) khách online, outbox/SignalR, nhận/giao và QR; (5) sơ chế/kiểm kê, quản lý, báo cáo và UAT. README hướng dẫn khởi tạo và nghiệm thu dữ liệu.

## 11. Tài liệu đối chiếu

- KiotViet F&B về chuyển bàn và tách hóa đơn. [Cập nhật đơn](https://www.kiotviet.vn/huong-dan-su-dung-kiotviet/fnb-cap-nhat-don/cap-nhat-don/)
- KiotViet F&B về định lượng, kiểm kê, nhập kho và xuất hủy. [Tổng quan F&B](https://www.kiotviet.vn/huong-dan-su-dung-kiotviet/fnb-he-thong-giai-phap-kiotviet/tong-quan-cac-nhom-giai-phap-kiotviet/)
- Square về lựa chọn bắt buộc, giới hạn topping, phụ thu và hiển thị trên phiếu. [Create and edit modifiers](https://squareup.com/help/us/en/article/5119-create-and-manage-item-modifiers)
- Square về tổ chức phiếu và tùy chọn trên màn hình pha chế. [Set up Square KDS](https://api.squareup.com/help/us/en/article/7944-get-started-with-square-kds-android)
- Microsoft Learn về hub/client dùng cho màn hình cập nhật tức thời. [ASP.NET Core SignalR](https://learn.microsoft.com/en-us/aspnet/core/tutorials/signalr?view=aspnetcore-10.0)
