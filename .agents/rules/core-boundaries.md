# Hạ tầng và ownership

- `lib/init.dart`: AppSP.init → ServiceLocator.initialize → device fingerprint; khởi chạy startupAuthentication nhưng không await mạng trước runApp. Splash chờ kết quả khi chọn route.
- `lib/app/services/service_locator.dart`: đăng ký hạ tầng hiện có; ApiService.bind trỏ singleton về instance chung. Không thêm service locator thứ hai.
- `lib/app/app_binding.dart`: LocaleNotifier, ThemeNotifier, PurchaseProvider có vòng đời app.
- `lib/core/services/`: tích hợp auth, device, WireGuard, IAP, ping và subscription polling. Đọc caller trước khi chọn service; tồn tại nhiều implementation không có nghĩa tất cả đều đang active.
- `lib/core/storage/`: dùng AuthService/AppSecureStorage cho token theo luồng hiện có, AppSP cho preferences. Không sao chép token sang preference chỉ để tiện đọc.
- `lib/data/api/api_service.dart`: transport HTTP chung, timeout, logging và retry có giới hạn. Không log thêm token, OTP, receipt hoặc private key.
- `lib/data/api/internal_api.dart`: các endpoint RPC đang dùng và orchestration API; kiểm tra caller trước khi sửa. ApiRoutes/ApiClient còn có interface khác, không suy ra endpoint mới từ tên route placeholder.
- `lib/data/controllers/`: adapter dữ liệu của login, IP check, allowlist; không phải GetxController giao diện.

Chỉ đánh dấu permanent/fenix khi vòng đời thực sự yêu cầu. `VpnLogic` được VpnBinding đăng ký permanent có guard; không tạo instance theo mỗi tab hoặc hủy khi đóng một View.
