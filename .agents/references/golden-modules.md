# Code tham chiếu thực tế

Không có module sample chung. Chọn mẫu theo trách nhiệm, đọc implementation mới nhất và không sao chép lỗi/tồn đọng chỉ vì là code tham chiếu.

| Nhu cầu | File/module tham chiếu | Điểm cần giữ |
|---|---|---|
| Binding + controller injection + async guard | lib/pages/ip_check, lib/data/controllers/ip_check_controller.dart | data riêng, isClosed/request guard |
| Shell/tab state nhỏ | lib/pages/home/home_logic.dart | Home không sở hữu tunnel |
| Trạng thái sống toàn app | lib/pages/vpn/vpn_binding.dart | guarded permanent registration |
| Tác vụ dài có cancel/retry | lib/pages/speed_test | generation guard, cancel khi screen dispose |
| Route arguments/result | lib/routes/app_navigator.dart, lib/pages/server_selection | ServerSelectionArguments, VpnLocation result |
| Auth form và adapter | lib/pages/auth/login, lib/data/controllers/login_auth_controller.dart | email/OTP/social và session setup |
| Theme/layout | lib/core/theme/app_colors.dart, lib/widgets/base_page.dart | semantic colors và insets |
| Transport test | test/data/api/api_service_test.dart | fake client, lỗi/retry kiểm soát được |

Phần cần thận trọng: internal_api.dart còn gộp nhiều trách nhiệm; services có nhiều implementation IAP; README gốc còn mô tả starter khác. Dùng caller đang active để quyết định, không nhân bản mọi pattern cũ.
