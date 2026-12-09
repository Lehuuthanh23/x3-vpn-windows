# Kiến trúc X3 VPN

Package Dart là `x3vpn`. Ứng dụng Flutter dùng GetX, GetMaterialApp và named routes.

```text
lib/main.dart → lib/init.dart → lib/app.dart
lib/app/          binding toàn app, service locator, constants, utilities
lib/pages/        các module: *_binding.dart, *_logic.dart, *_view.dart
lib/data/         API, controller truy cập dữ liệu, model response
lib/core/         auth/VPN/IAP/device services, storage, theme, localization
lib/routes/       AppRoutes, AppPages, AppNavigator
lib/widgets/      BasePage và UI dùng chung
plugins/flutter_speed_test_plus/   plugin local được pubspec tham chiếu
```

Luồng mặc định: Screen → Logic (GetxController) → data controller hoặc service/API hiện có → model → Logic cập nhật state → GetBuilder/Obx render.

- Binding đăng ký dependency; View không tự tạo HTTP client hoặc đăng ký service trong build.
- Logic điều phối nghiệp vụ và state. Data controller/service xử lý transport, storage, platform; model không phụ thuộc widget.
- Một số module hiện gọi internal_api trực tiếp trong Logic. Khi sửa lớn có thể tách phần truy cập dữ liệu ra controller, nhưng giữ hợp đồng và giới hạn phạm vi.
- Không áp mẫu Cubit/Bloc, domain/usecase/repository, Either, Retrofit hoặc GoRouter vào repo này nếu không có yêu cầu chuyển kiến trúc.
- `lib/core/` là thư mục trong app, không có package `core/` độc lập.
- Ưu tiên Android/iOS cho các tính năng VPN và IAP. Có thư mục nền tảng khác không đồng nghĩa chúng hỗ trợ đầy đủ tính năng.
