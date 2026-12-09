# Chuẩn bị project

1. Đọc git status, pubspec.yaml, .fvmrc và file module liên quan; giữ thay đổi có sẵn của người dùng.
2. Dùng SDK từ .fvmrc (hiện Flutter 3.44.0), kiểm tra `fvm flutter --version`. Không tự đổi pin để vượt lỗi môi trường.
3. Khi cần resolve dependency: `fvm flutter pub get` tại root. Dependency speed test là path `plugins/flutter_speed_test_plus`; không thay bằng package hosted.
4. Bootstrap thực tế: main → init → MyApp/GetMaterialApp → Splash; đọc Binding và AppPages trước khi chạy module riêng.
5. Xác định target Android/iOS, quyền VPN và tài khoản sandbox nếu cần test native. Kiểm tra platform config hiện tại, không suy đoán từ README starter.
