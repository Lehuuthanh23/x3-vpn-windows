# VPN, chọn server và allowlist

Điểm đọc: lib/pages/vpn, lib/core/services/vpn_service.dart, vpn_disconnect_scheduler.dart, device_subscription_helper.dart, lib/pages/server_selection và lib/pages/app_white_list.

1. Xác định user/subscription/device và server được chọn từ state/API hiện có; giữ phân biệt free/premium và quyền truy cập.
2. VpnLogic điều phối; VpnService làm việc với WireGuard. Hiển thị trạng thái theo tunnel/native event thật, không coi gọi connect() là đã kết nối.
3. Chặn connect/disconnect chồng nhau, bỏ qua kết quả request cũ và giữ xử lý timeout, permission denied, cấu hình lỗi.
4. Home/tab không sở hữu tunnel; đổi tab hoặc rebuild không được ngắt tunnel. Khi đổi auth/server, đọc flow reconnect/reset đang có trước sửa.
5. Server picker trả VpnLocation qua AppNavigator. Hủy picker không thay server; giữ current selection và server eligibility.
6. Allowlist dùng AppWhiteListController và dữ liệu device hiện hành; không suy ra nó là API danh sách ứng dụng cài trên máy. Giữ rollback/error khi lưu thất bại và cách áp thay đổi vào VPN đang có.
7. Test logic bằng fake phù hợp; xác minh connect/disconnect, đổi server, background/resume và quyền hệ thống trên thiết bị khi sửa native. Ghi rõ nếu chưa kiểm tra được phần thiết bị.
