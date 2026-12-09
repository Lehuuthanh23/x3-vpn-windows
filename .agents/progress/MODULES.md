# Bản đồ module X3 VPN

Đối chiếu source ngày 2026-12-08. “Có implementation” chỉ xác nhận code tồn tại, không phải chứng nhận test hoặc production-ready. Không kế thừa trạng thái/changelog của project mẫu.

| Module | Vị trí | Trách nhiệm | Trạng thái |
|---|---|---|---|
| Bootstrap/splash | lib/init.dart, lib/pages/splash | init, startup auth/app config, chọn route | Có implementation |
| Onboarding/privacy | lib/pages/auth/onboarding, lib/pages/auth/privacy_onboarding | giới thiệu, privacy flow | Có implementation |
| Login | lib/pages/auth/login | email OTP, Apple, Google | Có implementation |
| Home | lib/pages/home | shell và chọn tab | Có implementation |
| VPN | lib/pages/vpn | tunnel, trạng thái account, quota Free VPN, timer ngắt, free/premium UI | Có implementation |
| Server selection | lib/pages/server_selection | chọn location/server, trả kết quả | Có implementation |
| IP check | lib/pages/ip_check | kiểm tra IP public | Có implementation |
| Speed test | lib/pages/speed_test | ping/download/upload, cancel/retry | Có implementation |
| Allowlist | lib/pages/app_white_list | danh sách và lựa chọn app theo device | Có implementation |
| Purchase package | lib/pages/purchase_package | gói cước và IAP | Có implementation |
| Profile/support | lib/pages/profile | tài khoản, settings, liên hệ/ticket | Có implementation; kiểm tra riêng từng action khi sửa |
| Humble message | lib/pages/humble_message, lib/core/services/humble_message_service.dart | nội dung thông báo | Có implementation |
| Speed test plugin | plugins/flutter_speed_test_plus | plugin local đo tốc độ | Dependency path hiện hành |

Test sẵn có tập trung vào HTTP, decode WireGuard, HomeLogic, loading dialog và server picker; chưa chứng minh đủ bao phủ mọi module. Khi cập nhật bảng, ghi đúng phạm vi đã kiểm tra thay vì gắn nhãn done cho toàn app.
