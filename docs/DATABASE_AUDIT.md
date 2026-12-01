# Kiểm tra database cho code khởi tạo

Ngày kiểm tra: 01/12/2026. Nguồn: đặc tả v2, DDL, seed và smoke checks trong thư mục CoffeeShop.

## Phạm vi lưu trữ

DDL có 59 bảng và 2 view, đủ nhóm dữ liệu cho phạm vi đặc tả: quyền nhân viên; khách/địa chỉ/giỏ; menu/size/options/ưu đãi; bàn/đơn/snapshot; pha chế/hủy; bill/thu/hoàn; ca/quỹ; kho/quy đổi/công thức/sơ chế/kiểm kê; audit/outbox/idempotency.

Unique generated columns bảo vệ một đơn đang mở trên bàn, một ca mở mỗi quán, một công thức hoạt động. Unique mã ngân hàng chống ghi QR trùng theo tài khoản. Ledger có unique nguồn; snapshot giá và định lượng hỗ trợ lịch sử. Hai view tách reconciliation tồn và tổng thu/hoàn để tránh nhân bản số tiền do join.

## Điều kiện chưa thể kết luận chỉ từ DDL

| Nghiệp vụ | Kiểm tra bắt buộc trong Application Service |
|---|---|
| Checkout | Khóa giỏ, so giá, snapshot, idempotency, outbox cùng transaction |
| Nhận/gửi pha | Khóa đơn và nguyên liệu theo ID; gộp định lượng; ghi tồn/ledger một lần |
| Tách bill | Tổng số lượng phân bổ đúng lượng hiệu lực; giảm giá làm tròn; khóa sau thu |
| Thu/hoàn | Khóa bill/khoản thu/ca; không vượt tiền còn phải thu hoặc khoản thu gốc |
| Hủy món | Khóa dòng pha, phân biệt RESTOCK/WASTE, tổng hoàn kho không vượt xuất gốc |
| Hoàn tất đơn | Đủ tiền, đủ bàn giao; kiểm riêng pickup/delivery/COD |
| Công thức | Đúng loại đơn vị, option hợp lệ, tổng định lượng không âm |
| Phân quyền | Kiểm trạng thái tài khoản mỗi request, cùng quán, ownership khách |
| Kiểm kê | Kiểm row_version trước ghi sổ; tồn và ledger phải cập nhật cùng transaction |

Các CHECK không thay thế điều kiện liên bảng. Source ID kiểu polymorphic của audit/ledger không có FK tới mọi chứng từ, cần kiểm nguồn trong service. Version cần tăng bằng code, không tự tăng bởi database. Không kết luận hệ thống đã đủ nghiệp vụ triển khai khi chỉ có schema.

## Môi trường phát hiện

MySQL cài sẵn là 8.0.13: không đủ yêu cầu 8.0.16+ và không thực thi CHECK. Không dùng server này để nghiệm thu. Compose cung cấp MySQL 8.4 riêng trên localhost:3307, không thay server cũ. Init scripts chỉ chạy khi volume mới; không dùng để nâng cấp database có dữ liệu.

## Phạm vi code khởi tạo

Solution .NET 9 (theo lựa chọn dùng Visual Studio 2022) có controller menu categories, EF read model, health checks, OpenAPI, cấu hình secret cục bộ và unit tests vòng đời đơn. Chưa triển khai auth/JWT, các command giao dịch, worker/outbox, SignalR hay giao diện đầy đủ. Các endpoint ghi nghiệp vụ chưa được mở. EF context chỉ map categories; không gọi EnsureCreated/Migrate vì sẽ làm schema không đầy đủ. Khi bổ sung entity, map generated columns là server generated, decimal theo DDL và row_version là concurrency token.

Đã sửa lỗi seed thiếu created_at trên inventory_transactions: bổ sung UTC_TIMESTAMP(6) cho ledger tồn đầu kỳ. Bản cũ rollback toàn bộ transaction demo khi chạy strict mode. Schema không cần sửa để khắc phục lỗi seed này.

Theo dõi kết quả thực thi tại TEST_REPORT.md.
