# Bàn giao và phân công bảo trì

Cập nhật 08/12/2026. Các chức năng được yêu cầu bổ sung đã triển khai cả API, MySQL và giao diện. Tài liệu này thay thế danh sách công việc chưa làm trong bản bàn giao cũ. Cấu trúc vẫn là Controller → Service → DbContext, giao diện JavaScript gọi Web API.

## Phần đã hoàn thành

| Nhóm | Luồng và vị trí triển khai |
|---|---|
| Vai trò | Admin quản lý; Staff vận hành tổng hợp; Server, Barista, Cashier là ba nhiệm vụ tùy chọn. Permissions.cs và permissions.js; API kiểm tra quyền độc lập với menu. |
| Khu vực | Quản lý tạo khu vực, gán bàn; nhân viên lọc sơ đồ bàn theo khu vực. OperationSettingsService và operations.js. |
| Pha chế | Draft → Pending → Preparing → Done → Delivered; món không cần pha chế đi thẳng Delivered khi gửi. OrderService.Workflow.cs, sale.js và orders.js. |
| Tạm tính/QR | Xem/in tạm tính, đánh dấu bàn; sửa món xóa dấu cũ. Admin tải ảnh QR, thu ngân xác nhận chuyển khoản thủ công. receipt.js và operations.js. |
| Ca | Mở ca, thu/chi, tổng tiền mặt dự kiến, thực đếm/chênh lệch, đóng ca. ShiftService; không cộng chuyển khoản vào két. |
| Kho/công thức | Nhập kho xác nhận một lần; công thức theo phần món; trừ kho khi gửi món, thiếu tồn thì rollback cả đợt. InventoryService và inventory.js. |
| Kiểm kê | Phiếu nháp có tồn sổ và thực đếm; kiểm tra phiên bản tồn trước xác nhận; lưu lịch sử điều chỉnh. |
| Báo cáo | Tổng doanh thu, ngày, ca, phương thức, top món và tồn thấp. ReportService; chỉ Admin truy cập. |
| Món thêm | Một danh mục Products thông thường, có sữa đặc, trân châu, khăn lạnh. Không tạo bảng topping hoặc tùy chọn con. |
| Điện thoại | Menu thu gọn, giỏ đơn và form dùng được ở chiều rộng 390px; profile lan cho cùng Wi-Fi. |

## Cách thành viên còn lại tiếp nhận

1. Đọc README để chạy bằng Visual Studio, cấu hình Local và kết nối MySQL. Không chia sẻ appsettings.Local.json lên Git.
2. Đọc DTOs/OperationsRequests.cs, Controllers/OperationsControllers.cs và các Service tương ứng trước khi chỉnh giao diện.
3. Giữ expectedOrderVersion/expectedVersion trong request cập nhật. Khi gặp 409, tải lại dữ liệu; không tự gửi lại thanh toán.
4. Không đổi tồn bằng form nguyên liệu. Nhập hàng qua phiếu nhập; chênh lệch qua kiểm kê. Phiếu đã xác nhận không sửa.
5. Không đổi trực tiếp trạng thái món bằng SQL trong vận hành. Gửi món phải qua Service để đồng bộ trừ nguyên liệu.
6. Chạy test backend và browser sau thay đổi nghiệp vụ; dùng database test riêng như hướng dẫn kiểm thử.

## Công việc chuẩn bị nộp bài

- Thay thông tin ngân hàng/ảnh QR mẫu bằng tài khoản nhận tiền thật của quán demo.
- Chuẩn bị món, đơn vị, lượng công thức và số tồn phù hợp kịch bản; giá món thêm hiện là giá mẫu có thể sửa.
- Viết báo cáo môn học: use case, ERD từ database đã nâng cấp, sơ đồ trạng thái món và ảnh demo theo tài liệu kiểm thử.
- Hai thành viên tập demo bằng hai tài khoản Admin và Staff trên máy tính/điện thoại. Đây là phần hoàn thiện nội dung và thuyết trình, không phải các module còn thiếu cần lập trình.

## Giới hạn phạm vi đã thống nhất

QR là ảnh nhận tiền do quản lý cấu hình, chưa tích hợp đối soát ngân hàng tự động. Mỗi món bắt buộc có công thức và đủ nguyên liệu để gửi bán. Đã nhập đủ bộ 35 món/33 nguyên liệu theo dõi/81 dòng định lượng (không gồm đá/nước lọc), kể cả món thêm và hàng đóng gói. Hủy đơn đã gửi không tự hoàn nguyên liệu; xử lý hao hụt qua kiểm kê. Kích cỡ dùng món riêng nếu cần giá/công thức khác. Không thêm đa chi nhánh, kế toán hay mua hàng phức tạp.



## Bổ sung gộp/tách/hủy

OrderService.Changes.cs xử lý chuyển món giữa hai đơn có khóa và version, lưu OrderOperations; snapshot OrderItemStocks được chia đúng tỷ lệ khi tách số lượng, không thay đổi số tồn lúc gộp/tách. InventoryService.ReturnCancelledItem chỉ hoàn snapshot khi món còn Pending. CancellationCodes chứa mã hash, phạm vi đúng dòng/số lượng, hết hạn 15 phút và dùng một lần; cấp lại vô hiệu mã cũ. order-actions.js dùng chung cho Bán hàng và Pha chế, đồng thời hiển thị lịch sử ở chi tiết đơn.

Giao diện mới bỏ các khối form-help/info-note/order-hint, nhưng phải giữ form-error, stock-warning và order-audit. Không xóa lý do hủy/lịch sử giao dịch khi tiếp tục dọn giao diện. Đá/nước lọc có IsTracked=false, được gỡ khỏi công thức; không xóa các dòng lịch sử kho cũ.

## Quy trình hiện hành thay thế mã quản lý

Từ schema 05, dùng CancellationService, CancellationController và cancellations.js. Mã quản lý của bản 04 chỉ còn dữ liệu lịch sử; API hủy/bỏ trực tiếp trả 410. Thu ngân/phục vụ gửi yêu cầu có lý do; bếp duyệt/từ chối với lý do; yêu cầu/phản hồi/thông báo và snapshot món đều lưu MySQL. PendingItemId unique ngăn hai yêu cầu đang chờ cho cùng món, khóa order + version ngăn duyệt/hoàn kho hai lần. EnsureUnlocked bảo vệ mọi đường sửa/gửi/pha chế/thanh toán/điều chuyển.

Ảnh món qua ProductImageService và nút Ảnh tại Thực đơn; giữ field label, lỗi validation, thông báo và lịch sử khi tiếp tục chỉnh UI. POS dùng .pos-page để cố định chiều cao và cuộn các vùng riêng; điện thoại có .order-open cho bảng giỏ đơn. Các trang quản trị vẫn cuộn bình thường.

## Quyền tách biệt và timing mới nhất

Permissions.PrepareRoles chỉ còn Admin/Barista; ServeRoles gồm Admin/Staff/Server/Cashier. Không có ngoại lệ quản lý tự duyệt hủy. preparation.js đảm nhiệm hàng đợi; prep-clock.js tính đồng hồ/cảnh báo theo SentAt/StartedAt và chênh lệch giờ máy chủ. CompletedAt được giữ nguyên khi giao; BusinessRules.PreparationMinutes tính tổng thời gian hoàn tất của đơn. Không tạo thêm cột SQL vì các timestamp đã có. POS không render orderAuditHtml; chi tiết lịch sử vẫn giữ toàn bộ audit. Nút in chỉ xác nhận, không mở chức năng in hệ điều hành/trình duyệt.

## Bản bàn giao GitHub

Cài mới bằng root database.sql và README gốc, không lần lượt chạy các script nâng cấp. SQL mẫu được tạo ở database độc lập, không xuất từ dữ liệu quán thật. Schema hiện tại đã bỏ entity/mapping/bảng CancellationCodes; file 04 chỉ giữ để nâng cấp lịch sử, file 06 dọn bảng đó. Local, bản sao lưu, uploads, bin/obj và tài liệu giảng viên không đưa lên repository.
