# Startup và đăng nhập

Đọc lib/init.dart, SplashLogic, LoginLogic, LoginAuthController, AuthService và DeviceService.

- init khởi chạy startupAuthentication; mạng không chặn runApp. Splash chờ trước khi chọn route và tránh điều hướng lặp.
- Splash hiện ưu tiên onboardingV2 chưa hoàn thành → onboarding; nếu đã onboarding nhưng auth thất bại/thiếu token → login; còn lại → home.
- Login hỗ trợ email OTP, Apple và Google. Giữ save token, device setup, refresh profile/subscription và điều hướng theo implementation, không bỏ qua bước chỉ vì provider trả token.
- Giữ khả năng bỏ qua callback khi Logic đóng; không submit trùng hoặc điều hướng nhiều lần.
- Khi sửa logout/xóa tài khoản, đọc ProfileLogic và VpnLogic để xử lý session, tunnel, device và polling đúng thứ tự.
- Kiểm tra lần đầu, session hợp lệ, refresh thất bại, offline, OTP sai/hết hạn, social cancel và quay lại app. Không dùng credential thật trong test.
