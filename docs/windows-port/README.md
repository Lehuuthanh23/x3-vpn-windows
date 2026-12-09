# Hướng dẫn chuyển đổi X3 VPN sang Windows Desktop

Bộ tài liệu này mô tả lộ trình, cấu hình và cách xử lý kỹ thuật để mở rộng ứng dụng **X3 VPN** (`x3vpn`) chạy **song song trên 3 nền tảng: Android, iOS và Windows** từ **một codebase duy nhất**, giữ nguyên kiến trúc Flutter/GetX (`Binding → Logic → View`) và đầy đủ tính năng hiện có.

---

## 1. Hiện trạng codebase (căn cứ từ source, `pubspec.yaml`, `.fvmrc`)

- **Flutter SDK:** `3.44.0` (`.fvmrc`), Dart SDK `^3.6.0` (`pubspec.yaml`).
- **Kiến trúc:** GetX (`lib/pages/*_binding.dart`, `*_logic.dart`, `*_view.dart`), `ServiceLocator` (`lib/app/services/service_locator.dart`), `ApiService` (`lib/data/api/api_service.dart`), `internal_api.dart`.
- **Thư mục `windows/`:** Đã được tạo sẵn với `BINARY_NAME = "X3VPN"` (`windows/CMakeLists.txt`), cửa sổ mặc định `1280x720` (`windows/runner/main.cpp`), và `windows/flutter/generated_plugins.cmake` đã nhận các plugin:
  - `connectivity_plus`
  - `flutter_secure_storage_windows`
  - `share_plus`
  - `url_launcher_windows`
  - `wireguard_flutter`

---

## 2. Nguyên tắc chạy song song Android / iOS / Windows

1. **Một codebase, phân nhánh theo khả năng nền tảng (capability/platform guard):**
   - Tách helper kiểm tra nền tảng (ví dụ `AppPlatform.isDesktop`, `AppPlatform.isWindows`, `AppPlatform.supportsNativeIap`, `AppPlatform.supportsNativeGoogleSignIn`) thay vì rải rác `Platform.isIOS` khắp View/Logic.
   - Không nhân bản module trong `lib/pages/`; dùng chung `Logic`, `ApiService`, `models` và chỉ tách adapter ở tầng `lib/core/services/` hoặc layout responsive ở tầng `View`.
2. **Không phá vỡ luồng mobile đang chạy ổn định:**
   - Mọi thay đổi ở `VpnService`, `PurchaseProvider`, `LoginLogic`, `DeviceService`, `HomeScreen` phải giữ nguyên hành vi trên Android/iOS.
3. **Giữ nguyên toàn bộ tính năng nghiệp vụ:**
   - Kết nối/ngắt kết nối WireGuard, đổi server/quốc gia, Free VPN quota & auto-disconnect, Guest Login, Email OTP, Google Sign-In, quản lý thiết bị, chọn gói & quản lý thành viên (owner/shared), mua/gia hạn gói & redeem code, IP Check, Speed Test, App Allowlist (theo khả năng routing của Windows), đa ngôn ngữ (5 ngôn ngữ: `en`, `vi`, `ar`, `zh`, `th`).

---

## 3. Ma trận tương thích tính năng & plugin hiện tại trên Windows

| Tính năng / Package | File liên quan trong repo | Trạng thái trên Windows | Cần xử lý |
|---|---|---|---|
| **VPN WireGuard** (`wireguard_flutter: ^0.1.3`) | `lib/core/services/vpn_service.dart`, `lib/pages/vpn/vpn_logic.dart` | Có hỗ trợ Windows (Wintun / Service) | Cần quyền Administrator (UAC) hoặc Windows Helper Service; bổ sung kiểm tra quyền, kiểm tra bundle DLL (`wintun.dll`, `tunnel.dll`, `wireguard.exe`) và lifecycle khi sleep/exit |
| **Auto-disconnect khi hết giờ Free** | `lib/core/services/vpn_disconnect_scheduler.dart` | Đang no-op trên Windows (`!Platform.isAndroid && !Platform.isIOS`) | Dart `Timer` hoạt động khi app mở/ẩn tray; thêm Windows Task Scheduler hoặc Helper Service để ngắt tunnel kể cả khi app bị tắt |
| **Email OTP & Guest Login** | `lib/pages/auth/login/login_logic.dart`, `lib/data/api/internal_api.dart` | Chạy được ngay (Pure HTTP) | Không cần sửa API, chỉ test end-to-end |
| **Google Sign-In** (`google_sign_in: ^7.1.1`) | `lib/pages/auth/login/login_logic.dart`, `login_view.dart` | **KHÔNG hỗ trợ Windows** (sẽ crash khi bấm) | Dùng **OAuth 2.0 PKCE + Loopback `127.0.0.1`** mở browser bằng `url_launcher`, lấy `id_token` gửi vào `socialAuth(signWith: 'google')` |
| **Apple Sign-In** (`sign_in_with_apple: ^7.0.1`) | `lib/pages/auth/login/login_logic.dart`, `login_view.dart` | Đã guard `Platform.isIOS` | Ẩn trên Windows (giống Android) hoặc làm Web OAuth nếu nghiệp vụ yêu cầu |
| **In-App Purchase** (`in_app_purchase: ^3.1.6`) | `lib/core/services/in_app_purchase.dart`, `lib/pages/purchase_package/` | **KHÔNG hỗ trợ Windows** (rủi ro crash ngay tại `AppBinding`!) | Guard `PurchaseProvider._initialize()` trên desktop; thay luồng mua gói bằng **Web Checkout / Billing API + Polling** và giữ nguyên **Redeem Code** |
| **Secure Storage** (`flutter_secure_storage: ^9.2.4`) | `lib/core/storage/app_secure_storage.dart` | Có hỗ trợ (`flutter_secure_storage_windows`) | Cần cài **C++ ATL** trong Visual Studio Build Tools; lưu ý giới hạn kích thước credential và ngữ cảnh user/Admin |
| **Device Info & Fingerprint** (`device_info_plus: 11.3.0`, `cryptography: ^2.7.0`) | `lib/core/services/device_service.dart` | Chạy được, nhưng `getDeviceName()` chưa có nhánh Windows | Thêm nhánh `TargetPlatform.windows` đọc `deviceInfo.windowsInfo.computerName` |
| **Speed Test** (`plugins/flutter_speed_test_plus`) | `lib/pages/speed_test/speed_test_logic.dart`, `plugins/flutter_speed_test_plus/` | `MultiStreamSpeedTest` là **Pure Dart** (`dart:io`) | Khai báo thêm platform `windows` trong `plugins/flutter_speed_test_plus/pubspec.yaml` (hoặc đưa `MultiStreamSpeedTest` vào `lib/`) để build Windows sạch |
| **IP Check** | `lib/pages/ip_check/` | Chạy được ngay (Pure HTTP) | Tối ưu layout desktop |
| **App Allowlist / Split Tunneling** | `lib/pages/app_white_list/app_white_list_logic.dart` | Gọi API backend (`ConfigAllowAppOfDevice`) | Xác nhận với backend xem config trả về dùng IP-based (`AllowedIPs`) hay Android package name; hiển thị ghi chú phù hợp nếu Windows không hỗ trợ per-app |
| **Quản lý gói, thiết bị & thành viên** | `lib/pages/profile/` | Chạy được ngay (Pure HTTP) | Tối ưu layout dialog & màn Profile trên màn hình rộng |
| **Navigation & Responsive UI** | `lib/pages/home/home_view.dart`, `lib/core/utils/responsive_config.dart` | Đang thiết kế cho Mobile (BottomNav + FAB) | Bổ sung Desktop Shell (`NavigationRail` / Sidebar), `window_manager`, `tray_manager`, Single Instance Mutex |

---

## 4. Danh sách tài liệu trong thư mục

Đọc và thực hiện theo đúng thứ tự sau:

1. **[01-environment-setup.md](./01-environment-setup.md)** — Chuẩn bị máy build Windows, Visual Studio 2022, C++ ATL, Flutter `3.44.0`, kiểm tra `windows/` hiện có và chạy build thử lần đầu.
2. **[02-roadmap-and-phases.md](./02-roadmap-and-phases.md)** — Lộ trình triển khai 6 giai đoạn (Phase 0 → Phase 5) để chạy song song Android/iOS/Windows an toàn, có Definition of Done cho từng phase.
3. **[03-vpn-core-and-wireguard.md](./03-vpn-core-and-wireguard.md)** — Cấu hình WireGuard trên Windows, quyền UAC vs Windows Service, xử lý `VpnService`, lifecycle khi sleep/exit, và thiết kế `VpnDisconnectScheduler` cho Windows.
4. **[04-auth-iap-and-platform-services.md](./04-auth-iap-and-platform-services.md)** — Chi tiết xử lý Google OAuth PKCE Loopback, guard `PurchaseProvider` + Web Checkout, `DeviceService`, `AppSecureStorage`, `flutter_speed_test_plus`, và `AppWhiteList`.
5. **[05-desktop-ui-and-windows-ux.md](./05-desktop-ui-and-windows-ux.md)** — Responsive Desktop Shell (Sidebar vs BottomNav), `window_manager`, System Tray (`tray_manager`), Single Instance trong `windows/runner/main.cpp`, và UX chuột/bàn phím.
6. **[06-packaging-signing-and-qa.md](./06-packaging-signing-and-qa.md)** — Build Release, tạo bộ cài Inno Setup / MSIX, Code Signing (SmartScreen), checklist QA song song 3 nền tảng và xử lý lỗi thường gặp.
