# 04. Xử lý Auth, Thanh toán (IAP → Web), và các Service nền tảng

Tài liệu này hướng dẫn chi tiết cách chuyển đổi mọi service phụ thuộc Android/iOS trong codebase để chạy mượt trên Windows mà vẫn dùng chung code với mobile.

---

## 1. Tạo lớp phân nhánh nền tảng `AppPlatform`

Tạo file `lib/core/utils/app_platform.dart`:

```dart
import 'dart:io';
import 'package:flutter/foundation.dart';

abstract final class AppPlatform {
  static bool get isWindows => !kIsWeb && Platform.isWindows;
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;
  static bool get isIOS => !kIsWeb && Platform.isIOS;
  static bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);
  static bool get isMobile => isAndroid || isIOS;

  static bool get supportsNativeIap => isAndroid || isIOS;
  static bool get supportsNativeGoogleSignIn => isAndroid || isIOS;
  static bool get supportsAppleSignIn => isIOS;
}
```

Mọi điểm trong codebase đang kiểm tra `Platform.isIOS` để suy ra Android (ví dụ `if (!isIOS)` trong `login_view.dart` hoặc `Platform.isIOS ? 'ios' : 'android'`) đều phải rà soát lại bằng `AppPlatform`.

---

## 2. Authentication trên Windows

### 2.1. Email OTP & Guest Login
- **Không cần sửa API:** `requestEmailOtp`, `verifyEmailOtp`, `guestLogin`, `refreshAuthToken` trong `lib/data/api/internal_api.dart` và `lib/data/controllers/login_auth_controller.dart` đều dùng pure HTTP (`ApiService`).
- Cơ chế tự động `GuestLogin` khi nhận `ERROR_CODE_UNAUTHORIZED` (`ApiService.recoverGuestToken` trong `ServiceLocator`) hoạt động giống hệt mobile.

### 2.2. Google Sign-In trên Windows (OAuth 2.0 PKCE + Loopback)

**Vấn đề hiện tại:**
- `pubspec.yaml` dùng `google_sign_in: ^7.1.1` (chỉ hỗ trợ Android, iOS, macOS, Web — **không hỗ trợ Windows**).
- `lib/pages/auth/login/login_view.dart` hiện đang hiển thị nút Google cho mọi nền tảng `!Platform.isIOS`. Khi người dùng bấm trên Windows, `GoogleSignIn.instance.initialize(...)` trong `LoginLogic.loginWithGoogle` sẽ ném `MissingPluginException` / `UnimplementedError`.

**Giải pháp giữ nguyên tính năng Google Sign-In trên Windows:**

1. **Cấu hình trên Google Cloud Console:**
   - Tạo thêm **OAuth 2.0 Client ID** loại **Desktop app** (khác với Android/iOS client ID).
   - Phối hợp Backend xác nhận endpoint `/auth.user.v1.UserService/AuthGoogleOAuth2` chấp nhận `aud` là Desktop Client ID này (bên cạnh Android/iOS Client ID hiện có).
2. **Tạo `lib/core/services/windows_google_auth_service.dart`:**
   - Tạo `code_verifier` (chuỗi random 64 bytes base64url) và `code_challenge = BASE64URL(SHA256(code_verifier))` (dùng package `cryptography` đã có sẵn trong `pubspec.yaml`!).
   - Mở local HTTP server bằng `HttpServer.bind(InternetAddress.loopbackIPv4, 0)` để lấy một cổng rảnh `port` trên `http://127.0.0.1:<port>/callback`.
   - Mở trình duyệt hệ thống bằng `url_launcher` tới:
     ```text
     https://accounts.google.com/o/oauth2/v2/auth
       ?client_id=<WINDOWS_CLIENT_ID>
       &redirect_uri=http://127.0.0.1:<port>/callback
       &response_type=code
       &scope=openid%20email%20profile
       &code_challenge=<code_challenge>
       &code_challenge_method=S256
       &state=<random_state>
     ```
   - Khi trình duyệt redirect về `127.0.0.1:<port>/callback?code=...&state=...`:
     - Trả về 1 trang HTML ngắn gọn ("Đăng nhập thành công, bạn có thể đóng tab này và quay lại X3 VPN").
     - Đóng `HttpServer` (có timeout ~3 phút nếu người dùng đóng trình duyệt mà không đăng nhập).
   - Gọi `POST https://oauth2.googleapis.com/token` kèm `client_id`, `client_secret` (nếu Desktop client yêu cầu), `code`, `code_verifier`, `redirect_uri`, `grant_type=authorization_code`.
   - Nhận `id_token` và decode payload (hoặc gọi `userinfo`) lấy `email`, `sub` (`userIdentifier`).
3. **Nối vào `LoginLogic.loginWithGoogle` (`lib/pages/auth/login/login_logic.dart`):**
   - Nếu `AppPlatform.supportsNativeGoogleSignIn` → giữ nguyên luồng `GoogleSignIn.instance` hiện tại.
   - Nếu `AppPlatform.isWindows` → gọi `WindowsGoogleAuthService.signIn()` lấy `identityToken`, `email`, `userIdentifier`, rồi truyền thẳng vào:
     ```dart
     final accessToken = await _authController.signInWithSocial(
       provider: 'google',
       identityToken: result.idToken,
       userIdentifier: result.userId,
       email: result.email,
       authorizationCode: '',
       beforeSaveTokens: _disconnectVpnBeforeTokenSwap,
     );
     ```
   - Toàn bộ phần sau (`_setupDeviceForSocialLogin`, `_goToHome`, hộp thoại ngắt VPN trước khi login) được tái sử dụng 100%.

### 2.3. Apple Sign-In
- `LoginView` và `LoginLogic` đã chặn `Platform.isIOS`. Trên Windows tiếp tục ẩn nút Apple Sign-In giống Android (hoặc dùng cùng kỹ thuật Loopback OAuth với Apple Services ID nếu muốn bổ sung sau).

---

## 3. In-App Purchase & Mua gói trên Windows

### 3.1. Bắt buộc sửa lỗi crash startup ở `PurchaseProvider`

Hiện tại `lib/app/app_binding.dart` khởi tạo ngay `PurchaseProvider` khi mở app, và constructor của `PurchaseProvider` gọi `InAppPurchase.instance.isAvailable()`. Vì `in_app_purchase` không hỗ trợ Windows, cần thêm guard ngay đầu `PurchaseProvider._initialize()` trong `lib/core/services/in_app_purchase.dart`:

```dart
Future<void> _initialize() async {
  if (!AppPlatform.supportsNativeIap) {
    _isAvailable = false;
    _isLoading = false;
    _products = [];
    _notFoundIds = [];
    _queryProductError = null;
    _notify();
    return;
  }
  // ... giữ nguyên code iOS/Android hiện có ...
}
```

### 3.2. Giữ nguyên tính năng mua gói trên Windows (`lib/pages/purchase_package/`)

Trên Windows không có App Store/Google Play Billing, do đó màn `PackageScreen` (`lib/pages/purchase_package/purchase_package_view.dart`) cần phân nhánh theo `AppPlatform.supportsNativeIap`:

- **Mobile (Android/iOS):** Giữ nguyên luồng `PurchaseProvider` + `ReceiptIAP` + `SubscriptionPollingService`.
- **Windows:**
  1. **Lấy danh sách gói & giá:** Gọi API backend đã có sẵn (`FetchPlan` / `FetchPlanPrice` trong `internal_api.dart`, bao gồm cả trường `maxMember` theo `docs/Tài liệu api.md` cho gói Private).
  2. **Thanh toán:**
     - **Cách 1 (Khuyên dùng — Web Checkout):** Gọi API tạo đơn hàng (`/billing.v1.CustomerBillingService/OrderSubscription` đã thấy có trong danh sách `paths` của `/Me`) hoặc mở trang thanh toán web X3VPN bằng `url_launcher` kèm token/session hoặc yêu cầu đăng nhập web.
     - Sau khi mở trình duyệt, hiển thị nút *"Tôi đã thanh toán — Kiểm tra ngay"* kết hợp polling `SubscriptionPollingService.startPollingAfterPurchase(...)` để tự động cập nhật gói ngay khi backend xác nhận giao dịch.
     - **Cách 2 (Đổi mã / Redeem Code):** Luồng nhập mã Support Ticket / Redeem Code trong `ProfileLogic.submitSupportTicket` là pure HTTP nên chạy ngay trên Windows, có thể đặt thêm lối tắt ngay ở màn gói cước trên Windows.
  3. **Quản lý thành viên & gói được chia sẻ:** Toàn bộ tính năng `FetchSubscriptionMember`, `AddSubscriptionMember`, `RemoveSubscriptionMember` trong `SubscriptionMembersDialog` và `AccountInfoScreen` là pure HTTP → hoạt động đầy đủ trên Windows.

---

## 4. `DeviceService` (`lib/core/services/device_service.dart`)

### 4.1. Bổ sung tên thiết bị Windows

`device_info_plus: 11.3.0` đã hỗ trợ Windows. Cập nhật `DeviceService.getDeviceName()`:

```dart
} else if (defaultTargetPlatform == TargetPlatform.windows) {
  try {
    final windowsInfo = await deviceInfo.windowsInfo;
    final name = windowsInfo.computerName.trim();
    return name.isNotEmpty ? '$name (Windows)' : 'Windows PC';
  } catch (e) {
    debugPrint('Error getting Windows device info: $e');
    return 'Windows PC';
  }
}
```

Nhờ vậy, trong danh sách thiết bị của gói cước (`SubscriptionCard`), người dùng thấy rõ tên máy tính Windows (ví dụ `DESKTOP-ABC123 (Windows)`) thay vì `'X3VPN Device'`.

### 4.2. Device Fingerprint & Secure Storage
- `getDeviceFingerprint()` dùng `X25519()` (`cryptography`) và lưu vào `AppSecureStorage` → chạy tốt trên Windows.
- `flutter_secure_storage_windows` lưu dữ liệu vào **Windows Credential Manager** theo tài khoản Windows hiện tại.
- **Lưu ý quan trọng:**
  - Nếu user chạy app lần 1 bằng tài khoản Windows thường, lần 2 bằng "Run as different user (Admin khác)", Credential Manager sẽ là 2 kho khác nhau → sẽ sinh fingerprint khác và bị coi là thiết bị mới. Nếu cùng 1 tài khoản Windows có quyền Admin (UAC elevation), kho credential dùng chung bình thường.
  - Không lưu chuỗi quá lớn (~2.5 KB) vào một key duy nhất của `AppSecureStorage` trên Windows.

---

## 5. Speed Test (`plugins/flutter_speed_test_plus` & `lib/pages/speed_test/`)

Tin tốt: `SpeedTestLogic` (`lib/pages/speed_test/speed_test_logic.dart`) hiện **không gọi native code** mà dùng hoàn toàn `MultiStreamSpeedTest()` viết bằng **Pure Dart (`dart:io`)** trong `plugins/flutter_speed_test_plus/lib/src/multi_stream_speed_test.dart`.

Tuy nhiên `plugins/flutter_speed_test_plus/pubspec.yaml` hiện chỉ khai báo:

```yaml
flutter:
  plugin:
    platforms:
      android:
        package: com.softradix.flutter_speed_test_plus
        pluginClass: FlutterInternetSpeedTestPlugin
      ios:
        pluginClass: FlutterInternetSpeedTestPlugin
```

**Cách xử lý sạch nhất (chọn 1 trong 2):**
1. **Cách 1 (Khuyên dùng):** Chuyển file `multi_stream_speed_test.dart` vào `lib/core/services/multi_stream_speed_test.dart` và gỡ dependency local plugin `flutter_speed_test_plus` khỏi `pubspec.yaml` (nếu không còn file nào trong repo dùng `FlutterInternetSpeedTest` native). Khi đó Android, iOS, Windows đều dùng chung 1 file Dart thuần, không cần bảo trì plugin native thừa.
2. **Cách 2:** Giữ nguyên plugin, thêm khai báo `windows: dartPluginClass: ...` (no-op) trong `plugins/flutter_speed_test_plus/pubspec.yaml` để toolchain Windows không báo cảnh báo.

---

## 6. App Allowlist / Split Tunneling (`lib/pages/app_white_list/`)

Hiện tại `AppWhiteListLogic` lấy danh sách ứng dụng và cấu hình trực tiếp từ backend (`FetchAllowApp`, `FetchAllowAppOfDevice`, `ConfigAllowAppOfDevice`), và `VpnLogic.connect()` truyền cờ `enableAllowApp` khi gọi `fetchWgConfig`.

Cần làm rõ 2 trường hợp với Backend:
- **Trường hợp 1 (IP/Domain-based Split Tunneling):** Server tính sẵn danh sách `AllowedIPs` trong file `wg-quick` trả về → **Chạy tốt trên Windows mà không cần sửa gì ở client.**
- **Trường hợp 2 (Per-App Split Tunneling kiểu Android `ExcludedApplications`):** `wireguard-windows` **không hỗ trợ** lọc theo tên ứng dụng trong `wg-quick`.
  - Nếu backend thuộc trường hợp này: trên Windows cần ẩn mục chọn ứng dụng hoặc hiện thông báo rõ ràng *"Split Tunneling theo ứng dụng hiện chỉ hỗ trợ trên di động"*, đồng thời luôn truyền `enableAllowApp: false` khi gọi `fetchWgConfig` trên Windows để tránh nhận config không tương thích.
