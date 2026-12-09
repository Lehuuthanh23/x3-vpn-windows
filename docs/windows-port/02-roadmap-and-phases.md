# 02. Lộ trình chuyển đổi sang Windows (Phase 0 → Phase 5)

Lộ trình này được thiết kế để **mỗi giai đoạn đều build và chạy được**, không làm gián đoạn bản phát hành Android/iOS hiện tại.

---

## Tổng quan các giai đoạn

```text
Phase 0: Platform Guard & Build Xanh trên Windows (không crash startup)
   ↓
Phase 1: VPN Core trên Windows (WireGuard + Wintun + Admin/Service + Auto-Disconnect)
   ↓
Phase 2: Auth & Billing trên Windows (Google OAuth PKCE + Web Checkout + DeviceService)
   ↓
Phase 3: Desktop UX & Window Lifecycle (Responsive Sidebar, Window Manager, System Tray, Single Instance)
   ↓
Phase 4: Kiểm thử tính năng phụ trợ & Đồng bộ 5 ngôn ngữ (SpeedTest, IP Check, Allowlist, Members)
   ↓
Phase 5: Đóng gói Installer, Code Signing & QA song song Android / iOS / Windows
```

---

## Phase 0 — Chuẩn hóa Platform Guard & Build xanh trên Windows

**Mục tiêu:** App build và khởi chạy được trên Windows, vào được màn hình chính ở chế độ Guest/Email OTP mà không crash plugin.

**Các việc cần làm:**
1. Tạo tiện ích nhận diện nền tảng tập trung tại `lib/core/utils/app_platform.dart`:
   - `isWindows`, `isDesktop`, `isMobile`
   - `supportsNativeIap` (`Platform.isAndroid || Platform.isIOS`)
   - `supportsNativeGoogleSignIn` (`Platform.isAndroid || Platform.isIOS`)
   - `supportsAppleSignIn` (`Platform.isIOS`)
2. Guard `PurchaseProvider._initialize()` trong `lib/core/services/in_app_purchase.dart` để không gọi `InAppPurchase.instance` khi `!AppPlatform.supportsNativeIap`.
3. Cập nhật `plugins/flutter_speed_test_plus/pubspec.yaml` (hoặc tách `MultiStreamSpeedTest` sang `lib/core/services/`) để không lỗi plugin registration trên Windows.
4. Cập nhật `DeviceService.getDeviceName()` (`lib/core/services/device_service.dart`) thêm nhánh `TargetPlatform.windows`.
5. Guard `SystemChrome.setEnabledSystemUIMode` trong `lib/main.dart` (chỉ gọi trên mobile nếu cần, dù trên desktop là no-op).
6. Chạy `flutter build windows --debug` và xác nhận app mở lên, gọi được `GuestLogin`, `FetchAppConfig`, `FetchAvailableCountry`.

**Tiêu chí hoàn thành (DoD):**
- `flutter run -d windows` mở app không crash.
- Android và iOS vẫn build/test bình thường.

---

## Phase 1 — VPN Core & Auto-Disconnect trên Windows

**Mục tiêu:** Kết nối, ngắt kết nối, đổi server, kiểm tra IP qua tunnel và tự động ngắt khi hết thời gian Free VPN hoạt động ổn định trên Windows.

**Các việc cần làm:**
1. Kiểm tra hoạt động thực tế của `wireguard_flutter: ^0.1.3` trên Windows 10 & Windows 11 (x64):
   - Xác nhận CMake đóng gói đủ `wintun.dll`, `tunnel.dll`, `wireguard.exe` vào thư mục build.
   - Cấu hình quyền chạy: bước đầu bật `requireAdministrator` trong `windows/runner/runner.exe.manifest` để kiểm chứng toàn bộ luồng; sau đó (hoặc ở Phase 5) nâng cấp lên kiến trúc **Windows Helper Service** nếu muốn chạy UI không cần UAC mỗi lần mở.
2. Cập nhật `VpnService` (`lib/core/services/vpn_service.dart`):
   - Xử lý độ trễ cài đặt route của Wintun trên Windows (polling `stage()` + đảm bảo `stopVpn()` chờ service dừng hẳn trước khi cho `connect()` lại).
   - Bổ sung kiểm tra quyền Admin trên Windows trước khi gọi `startVpn()` để hiển thị thông báo rõ ràng thay vì timeout 15 giây.
3. Triển khai `VpnDisconnectScheduler` cho Windows (`lib/core/services/vpn_disconnect_scheduler.dart`):
   - Giữ Dart `Timer` khi app đang mở/ẩn System Tray.
   - Bổ sung cơ chế Windows Task Scheduler (`schtasks`) hoặc Helper Service để tự dừng tunnel `WireGuardTunnel$x3` đúng hạn ngay cả khi app bị tắt.
4. Xử lý sạch trạng thái kết nối khi thoát app hoặc máy tính Sleep/Resume.

**Tiêu chí hoàn thành (DoD):**
- Kết nối VPN thành công (IP đổi đúng server đã chọn, `ValidateVpnIp` pass).
- Ngắt kết nối thành công, mạng Windows phục hồi ngay (không bị mất internet / treo DNS).
- Connect → Kill app → Mở lại app → Vẫn nhận diện đúng trạng thái đang kết nối → Disconnect → Connect lại không bị treo.
- Hết giờ Free VPN tự ngắt tunnel và gọi `StopFreeVpn`.

---

## Phase 2 — Authentication & Thanh toán trên Windows

**Mục tiêu:** Người dùng Windows có đầy đủ mọi phương thức đăng nhập và mua/gia hạn gói như mobile.

**Các việc cần làm:**
1. **Google Sign-In cho Windows:**
   - Giữ nguyên `google_sign_in` cho Android/iOS.
   - Viết `WindowsGoogleAuthService` dùng OAuth 2.0 PKCE + Loopback HTTP server (`http://127.0.0.1:<port>`) + `url_launcher`.
   - Đổi `code` lấy `id_token` và gọi chung `_authController.signInWithSocial(provider: 'google', ...)` hiện có.
2. **Apple Sign-In:**
   - Giữ ẩn trên Windows (giống Android), hoặc thêm Web OAuth nếu nghiệp vụ yêu cầu.
3. **Mua gói & Gia hạn trên Windows (`lib/pages/purchase_package/`):**
   - Hiển thị danh sách gói từ API backend (`FetchPlan` / `FetchPlanPrice`) khi `!AppPlatform.supportsNativeIap`.
   - Khi bấm mua: mở trang Web Checkout của X3VPN qua `url_launcher` (hoặc gọi `OrderSubscription` lấy payment URL) + hiển thị trạng thái chờ và poll `FetchSubscription` qua `SubscriptionPollingService` để tự động kích hoạt gói ngay khi thanh toán xong.
   - Đảm bảo nút **Redeem Code / Support Ticket** hoạt động bình thường trên Windows.
4. Kiểm thử toàn bộ luồng **Chọn gói + Quản lý thành viên (Owner / Shared)** (`_showSubscriptionChooser`, `SubscriptionMembersDialog`, `leaveSharedSubscription`).

**Tiêu chí hoàn thành (DoD):**
- Đăng nhập bằng Email OTP, Google Sign-In và Guest hoạt động trơn tru trên Windows.
- Người dùng Windows xem được gói, mua/nâng cấp gói qua web hoặc redeem code và app tự cập nhật trạng thái Premium.

---

## Phase 3 — Desktop UI, Window Management & System Tray

**Mục tiêu:** Ứng dụng có giao diện và hành vi tự nhiên như một phần mềm VPN Windows thực thụ, không chỉ là app điện thoại phóng to.

**Các việc cần làm:**
1. Thêm các package desktop (chỉ kích hoạt khi `AppPlatform.isDesktop`):
   - `window_manager`: giới hạn kích thước tối thiểu, đặt tiêu đề, chặn nút `X` (close) để ẩn xuống System Tray khi VPN đang bật.
   - `tray_manager`: icon System Tray hiển thị trạng thái kết nối, menu chuột phải (*Mở X3 VPN*, *Kết nối / Ngắt kết nối*, *Thoát hoàn toàn*).
   - `launch_at_startup` (tùy chọn trong Settings: *Khởi động cùng Windows*).
2. Thêm **Single Instance Mutex** trong `windows/runner/main.cpp` để ngăn mở 2 cửa sổ X3 VPN cùng lúc (gây xung đột tunnel `x3`).
3. Nâng cấp `HomeScreen` (`lib/pages/home/home_view.dart`) hỗ trợ responsive:
   - Màn hình hẹp (`< 840px` hoặc Mobile): giữ nguyên `CustomNavigationBar` + `CenterNavButton`.
   - Màn hình rộng Desktop (`>= 840px`): hiển thị **Sidebar / NavigationRail bên trái** với cùng màu nền `#0B132B` / `#142441`, nút kết nối nổi bật và khu vực nội dung giới hạn `maxWidth` hợp lý để không bị giãn vỡ chữ.
4. Cập nhật `ResponsiveConfig` (`lib/core/utils/responsive_config.dart`) hỗ trợ breakpoint Desktop.

**Tiêu chí hoàn thành (DoD):**
- Không mở được 2 instance cùng lúc; mở lại shortcut khi app đang ẩn dưới tray sẽ hiện lại cửa sổ.
- Đóng cửa sổ khi VPN đang chạy sẽ ẩn xuống tray thay vì làm rớt mạng đột ngột.
- Thoát hoàn toàn từ System Tray sẽ ngắt VPN và gọi `StopFreeVpn` (nếu đang dùng gói free) trước khi tắt tiến trình.

---

## Phase 4 — Tính năng phụ trợ & Đa ngôn ngữ

**Mục tiêu:** Đảm bảo không còn chức năng nào bị thiếu hoặc hiển thị sai trên Windows.

**Các việc cần làm:**
1. **Speed Test (`lib/pages/speed_test/`):** Kiểm thử tải xuống/tải lên/ping qua `MultiStreamSpeedTest` cả khi tắt và bật VPN trên Windows.
2. **IP Check (`lib/pages/ip_check/`):** Kiểm thử hiển thị IP, bản đồ thế giới (`countries_world_map`) ở kích thước cửa sổ desktop.
3. **App Allowlist (`lib/pages/app_white_list/`):** Phối hợp backend kiểm tra cách hoạt động của `enableAllowApp` trên WireGuard Windows; nếu chỉ hỗ trợ IP-based hoặc chưa hỗ trợ per-app trên Windows, hiển thị thông báo rõ ràng bằng cả 5 ngôn ngữ (`en`, `vi`, `ar`, `zh`, `th`).
4. **Đa ngôn ngữ:** Kiểm tra lại toàn bộ chuỗi mới thêm cho Windows (UAC, System Tray, Google OAuth, Web Checkout) đủ 5 file `app_localizations_*.dart`.

---

## Phase 5 — Đóng gói, Ký số (Code Signing) & QA đa nền tảng

**Mục tiêu:** Sẵn sàng phát hành bản Windows chính thức song song với CH Play và App Store.

**Các việc cần làm:**
1. Build Release: `flutter build windows --release`.
2. Tạo bộ cài **Inno Setup (`.exe`)** kèm VC++ Redistributable và cấu hình gỡ cài đặt sạch (dừng & gỡ service `WireGuardTunnel$x3` khi uninstall).
3. Ký số (Code Signing) file `X3VPN.exe` và file installer `.exe` để vượt Windows SmartScreen.
4. Chạy bộ test hồi quy đầy đủ trên cả 3 nền tảng: **Windows 10/11**, **Android**, **iOS**.
