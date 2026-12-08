# Kiểm thử và demo

Cập nhật 08/12/2026: 31/31 test backend đạt. Test dùng MySQL riêng coffee_shop_test_<guid>, không ghi giao dịch thử vào database quán. Bộ browser e2e dùng coffee_shop_browser_<guid>, server/webroot riêng và dọn DB trong finally.

## Backend

- Xác thực, phân quyền vai trò, khóa tài khoản và token; bàn bị chiếm, version cũ, thanh toán đồng thời, giá chốt và ca.
- Kho/công thức bắt buộc, thiếu nguyên liệu rollback, xác nhận phiếu nhập một lần, kiểm kê xung đột, doanh thu không nhân đôi.
- Gộp/tách giữ giá/trạng thái, chia đúng snapshot nguyên liệu theo số lượng, không trừ kho lại; rollback tách sai; hai request tách chỉ một thành công.
- Gửi yêu cầu hủy cần lý do; thu ngân gửi được, bếp duyệt được; chặn tự duyệt của cả quản lý, người ngoài không đọc/duyệt yêu cầu riêng.
- Khi chờ duyệt khóa đúng món, chặn thu tiền/gộp/tách và khóa toàn bộ đơn nếu yêu cầu hủy đơn; dòng khác vẫn được làm.
- Từ chối giữ nguyên tồn/món và mở lại thao tác; cho gửi lần mới nhưng giữ lịch sử cũ. Hai người cùng duyệt chỉ một thành công.
- Đồng ý hủy Pending hoàn đúng lượng gốc dù công thức đã đổi; hoàn một lần; Preparing không hoàn vật tư đã dùng. Hủy cả đơn gồm món nháp/chờ làm giải phóng bàn và giữ lịch sử.
- Thông báo đến bếp và phản hồi đúng người gửi; đánh dấu đã đọc không cho người khác thực hiện.
- Tải ảnh chỉ Admin, chặn SVG giả tên PNG, lưu ảnh PNG hợp lệ và gỡ về mặc định. File test nằm trong webroot tạm.

## Trình duyệt

run-e2e.ps1 chạy e2e.mjs → kitchen-e2e.mjs. Kiểm tra cuộn vùng bàn/món riêng trên desktop và điện thoại 390×844, body không tràn/cuộn; tải ảnh qua màn hình Thực đơn và menu hiển thị ảnh thật/default, gỡ về default.

Hai phiên trình duyệt đăng nhập Cashier và Barista: thu ngân gửi hủy cà phê, bếp nhận thông báo/từ chối với lý do, quầy thấy phản hồi; gửi hủy nhiều món và bếp đồng ý, kho hoàn đúng; tạo món mới rồi hủy toàn bộ đơn gồm một món đang làm và một món chờ làm, bếp duyệt, chỉ nguyên liệu chưa làm được hoàn và bàn trở lại trống. Admin xem đủ ba yêu cầu và kết quả trong lịch sử.

Ảnh minh chứng: tmp/kitchen-ui/desktop-independent-scroll.png, mobile-independent-scroll.png, mobile-kitchen-request.png, mobile-cashier-feedback.png, manager-cancellation-history.png. Ảnh test 1px chỉ để kiểm tra upload, không đưa vào dữ liệu quán thật.

live-check.mjs đọc máy chủ thật, kiểm tra 16 trang/điện thoại, không tạo đơn. smoke.mjs giả lập lỗi bàn bị chiếm, mất phản hồi thanh toán không thu lại, in phiếu và phiên hết hạn.

## Demo

1. Mở hai điện thoại/cửa sổ đăng nhập Cashier và Barista (hoặc Staff khác nhau); Admin tạo tài khoản trước.
2. Phục vụ gọi món/gửi bếp. Thu ngân mở đơn, chọn Yêu cầu hủy, chọn món/toàn bộ đơn và lý do.
3. Bếp bấm thông báo hoặc Yêu cầu hủy, xem chi tiết, Đồng ý/Từ chối kèm phản hồi.
4. Quầy xem kết quả ở thông báo và đơn. Admin xem lịch sử; kiểm tra kho hoàn đúng khi còn chờ pha chế.
5. Admin tải ảnh món, quay lại POS kiểm tra ảnh và cuộn bàn/món độc lập.

Kiểm thử tự động dùng Chrome mô phỏng kích thước điện thoại; cần thử thêm kết nối Wi-Fi trên thiết bị thật của nhóm. Chưa kiểm thử máy in nhiệt hoặc tải đông người dùng. Hướng dẫn chạy lệnh nằm trong README.


## Cập nhật kiểm thử phân quyền / thời gian / xác nhận in

Ba test backend bổ sung: Staff/Server/Cashier không thao tác bếp, Barista không gửi/giao hoặc tự yêu cầu hủy; StartedAt/CompletedAt ghi đúng, thời lượng giữ nguyên sau giao và trả về cả đơn; Admin không tự duyệt hủy.

E2E mở hai order trong database test riêng, đặt SentAt quá 70 giây và StartedAt quá 310 giây để kiểm tra màu vàng/đỏ mà không phải chờ thời gian thật. Các thay đổi thời điểm chỉ được thực hiện nếu tên database khớp coffee_shop_browser_<guid>. Bếp hoàn tất món và thời gian xuất hiện trên POS. Thu ngân xác nhận giao/thu tiền; nút In tạm tính/In hóa đơn không gọi window.print (spy kiểm tra), chỉ hiển thị toast. Kiểm tra vùng bàn 3 hàng × 5 cột, menu cao hơn và giỏ hiện tại không chứa lịch sử hủy/gộp/tách. Ảnh kitchen-timing-alerts.png nằm trong tmp/kitchen-ui.

## Kiểm tra file bàn giao database.sql

scripts/Test-DatabaseSql.ps1 đã import bản SQL đầy đủ vào database ngẫu nhiên riêng, đối chiếu 4 khu vực/28 bàn/8 danh mục/35 món/33 nguyên liệu/81 dòng công thức/5 tài khoản, không còn CancellationCodes và không có giao dịch bán mẫu. Đã xác minh nâng cấp/seed gọi lại không cộng dữ liệu, 5 tài khoản đăng nhập đúng vai trò và luồng gửi món → bếp bắt đầu/hoàn tất → giao → thu tiền. Bán 2 cà phê sữa thu 60.000, trả 40.000 từ 100.000; xuất 40g cà phê và 60ml sữa đặc. Các giao dịch kiểm thử này chỉ nằm trong database tạm và đã dọn sau kiểm tra.
