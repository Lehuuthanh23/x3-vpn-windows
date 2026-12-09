# 05. Giao diện Desktop, Quản lý cửa sổ & Trải nghiệm Windows

Mục tiêu của giai đoạn này là giữ **đồng bộ ngôn ngữ thiết kế tối hiện đại** của X3 VPN (`#0B132B` → `#142441`, card `#2C5BB8`, badge vàng `#F7D477 → #F5C04A`, icon cyan `#35C4CC`), đồng thời mang lại trải nghiệm tự nhiên trên màn hình lớn, chuột, bàn phím và khay hệ thống (System Tray) của Windows.

---

## 1. Kiến trúc Layout Responsive (1 codebase cho cả Mobile & Desktop)

### 1.1. Phân nhánh Navigation trong `HomeScreen` (`lib/pages/home/home_view.dart`)

Hiện tại `HomeScreen` dùng `CustomNavigationBar` (bottom bar) + `CenterNavButton` (FAB nổi ở giữa). Trên cửa sổ Windows `1280x720`, thanh điều hướng đáy sẽ bị kéo giãn quá rộng và lãng phí không gian dọc.

Đề xuất dùng `LayoutBuilder` với breakpoint **`840px`** (hoặc `AppPlatform.isDesktop && constraints.maxWidth >= 840`):

- **Chiều rộng `< 840px` (Android, iOS, hoặc cửa sổ Windows thu nhỏ):**
  - Giữ nguyên 100% `BasePage` + `CustomNavigationBar` + `CenterNavButton` như hiện tại.
- **Chiều rộng `>= 840px` (Windows Desktop tiêu chuẩn):**
  - Bố cục `Row`:
    - **Sidebar bên trái (`width: 240px`, nền `#142441`, viền phải `separator`):**
      - Logo X3 VPN + trạng thái kết nối nhỏ (chấm xanh/xám).
      - Nút chính **VPN** nổi bật (dùng gradient vàng `#F5C04A → #F08A4B` khi đang chọn, đồng bộ với `CenterNavButton`).
      - 4 mục điều hướng còn lại với đúng 4 icon SVG đang dùng:
        - `assets/icon/ic_ip_check.svg` (Kiểm tra IP)
        - `assets/icon/ic_speed_test.svg` (Đo tốc độ)
        - `assets/icon/ic_package.svg` (Gói cước)
        - `assets/icon/ic_account.svg` (Tài khoản)
      - Phần cuối Sidebar: nút chọn ngôn ngữ (`LanguageSelectorButton`) và phiên bản app.
    - **Vùng nội dung bên phải (`Expanded`):**
      - Giữ nền `pageGradient`.
      - Bọc nội dung chính trong `Center` + `ConstrainedBox(maxWidth: 760)` (riêng màn VPN / SpeedTest / IP Check có thể dùng layout 2 cột khi chiều rộng > 1000px: cột trái là nút Power + trạng thái, cột phải là Card server + thông tin IP/thời lượng).

### 1.2. Cập nhật `ResponsiveConfig` (`lib/core/utils/responsive_config.dart`)

Hiện `ResponsiveConfig` chỉ kiểm tra `Platform.isIOS` để scale theo `IPhoneSize`, còn lại trả về `defaultSize`.
- Trên Windows, giữ nguyên `defaultSize` nhưng bổ sung các getter:
  - `ResponsiveConfig.isDesktopLayout(BuildContext context)` (`MediaQuery.sizeOf(context).width >= 840`)
  - `ResponsiveConfig.contentMaxWidth(BuildContext context)` (tránh các card như `_LocationSelectorCard`, `SubscriptionCard`, `SettingsSection`, form `LoginView` bị giãn ngang hết 1280px).

### 1.3. Chuột, Hover & Bàn phím trên Desktop

- **Scroll:** Trên Windows, `BouncingScrollPhysics` (kiểu iOS) kéo chuột không tự nhiên; nên để mặc định `ClampingScrollPhysics` khi `AppPlatform.isDesktop` và hỗ trợ con lăn chuột mượt mà.
- **Hover / Cursor:** Các nút dùng `InkWell` / `FilledButton` / `OutlinedButton` đã có hiệu ứng hover và con trỏ bàn tay mặc định; kiểm tra các `GestureDetector` tùy chỉnh (như nút Power ở `VpnScreen`) bọc thêm `MouseRegion(cursor: SystemMouseCursors.click)`.
- **Phím tắt (Shortcuts):** Cho phép bấm `Enter` để submit ở `LoginView` và `SubscriptionMembersDialog` (đã có `onSubmitted`), `Esc` để đóng `CustomDialog`.

---

## 2. Quản lý cửa sổ (`window_manager`)

Thêm package `window_manager` vào `pubspec.yaml` (chỉ gọi trong `if (AppPlatform.isDesktop)` để không ảnh hưởng Android/iOS).

Trong `lib/init.dart` (hoặc `lib/core/services/desktop_window_service.dart` gọi sau `WidgetsFlutterBinding.ensureInitialized()`):

```dart
if (AppPlatform.isDesktop) {
  await windowManager.ensureInitialized();
  const options = WindowOptions(
    size: Size(1080, 720),
    minimumSize: Size(420, 680),
    center: true,
    title: 'X3 VPN',
    backgroundColor: Color(0xFF0B132B),
  );
  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.show();
    await windowManager.focus();
  });
  await windowManager.setPreventClose(true);
}
```

### Xử lý nút đóng cửa sổ (`onWindowClose`)

Đăng ký `WindowListener`:
- Khi người dùng bấm nút `X` trên cửa sổ:
  - Nếu đang thu nhỏ xuống System Tray được bật (mặc định nên bật khi VPN đang kết nối): gọi `await windowManager.hide()` để **giữ VPN chạy ngầm dưới khay hệ thống**, không làm ngắt kết nối đột ngột.
  - Nếu người dùng chọn **Thoát hoàn toàn** từ menu System Tray:
    1. Nếu VPN đang kết nối (hoặc đang dùng Free session), gọi `await Get.find<VpnLogic>().disconnect()` để ngắt tunnel và gọi `StopFreeVpn`.
    2. Hủy icon tray (`trayManager.destroy()`).
    3. Gọi `windowManager.setPreventClose(false)` rồi `windowManager.close()`.

---

## 3. System Tray (`tray_manager`)

Thêm package `tray_manager` (chỉ chạy trên Desktop) và chuẩn bị 2 file `.ico` nhỏ trong `assets/icon/`:
- `tray_disconnected.ico` (icon X3 VPN mặc định)
- `tray_connected.ico` (icon X3 VPN có chấm xanh lá / viền sáng báo hiệu đang kết nối)

**Tích hợp với `VpnLogic`:**
- Lắng nghe `VpnLogic.revision` (hoặc `ever(vpnLogic.revision, ...)`): mỗi khi `vpnLogic.status` đổi giữa `connected` và `disconnected`, tự động cập nhật:
  - Icon khay hệ thống (`trayManager.setIcon(...)`).
  - Tooltip (`X3 VPN — Đã kết nối (<tên quốc gia>)` / `X3 VPN — Chưa kết nối`).
  - Menu chuột phải:
    - **Mở X3 VPN** → `windowManager.show()` + `windowManager.focus()`
    - **Kết nối** / **Ngắt kết nối** → gọi `VpnLogic.connect()` / `VpnLogic.disconnect()`
    - Dấu ngăn cách
    - **Thoát X3 VPN** → ngắt VPN sạch rồi tắt app.
- Click trái / double-click vào icon tray → hiện và focus lại cửa sổ chính.

---

## 4. Chống mở nhiều cửa sổ cùng lúc (Single Instance)

Nếu người dùng mở 2 tiến trình `X3VPN.exe` song song, cả hai sẽ cùng đọc/ghi `AppSecureStorage`, cùng giữ `VpnLogic` và tranh chấp tunnel `WireGuardTunnel$x3`.

Xử lý ngay trong `windows/runner/main.cpp` bằng Win32 **Named Mutex** (không cần thêm plugin):

```cpp
// Đặt ngay đầu wWinMain, trước khi tạo FlutterWindow
HANDLE hMutex = ::CreateMutexW(nullptr, TRUE, L"Global\\com.x3vpn.app.SingleInstance");
if (hMutex != nullptr && ::GetLastError() == ERROR_ALREADY_EXISTS) {
  // Tìm cửa sổ X3VPN đang chạy và đưa lên trước
  HWND existing = ::FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", L"X3VPN");
  if (existing != nullptr) {
    ::ShowWindow(existing, SW_RESTORE);
    ::SetForegroundWindow(existing);
  }
  ::CloseHandle(hMutex);
  return EXIT_SUCCESS;
}
```

*(Nhớ gọi `::ReleaseMutex(hMutex); ::CloseHandle(hMutex);` trước khi `return EXIT_SUCCESS;` ở cuối `wWinMain`.)*

---

## 5. Khởi động cùng Windows (Tùy chọn trong Settings)

- Thêm 1 switch trong `SettingsSection` (chỉ hiển thị khi `AppPlatform.isWindows`): *"Khởi động cùng Windows"*.
- Nếu dùng **Phương án B (Helper Service / UI không cần UAC)**: dùng package `launch_at_startup` (ghi vào `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`).
- Nếu dùng **Phương án A (UI có `requireAdministrator`)**: đăng ký Scheduled Task dạng `ONLOGON` với quyền cao nhất (`RL HIGHEST`), vì Windows tự động bỏ qua các app cần UAC trong Registry `Run`.
