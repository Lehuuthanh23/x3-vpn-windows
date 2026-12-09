# 03. VPN Core, WireGuard & Auto-Disconnect trên Windows

Đây là phần cốt lõi nhất khi chuyển X3 VPN sang Windows. Toàn bộ luồng VPN hiện tại đi qua:

- `lib/core/services/vpn_service.dart` (`WireGuardFlutter.instance`)
- `lib/pages/vpn/vpn_logic.dart` (quản lý trạng thái, uptime, `StartFreeVpn`/`StopFreeVpn`, đổi server)
- `lib/core/services/vpn_disconnect_scheduler.dart` (hẹn giờ ngắt kết nối khi hết Free quota)

---

## 1. Cách `wireguard_flutter` hoạt động trên Windows

Trong `pubspec.yaml`, dự án đang dùng `wireguard_flutter: ^0.1.3` và `windows/flutter/generated_plugins.cmake` đã link sẵn plugin này.

Trên Windows, `wireguard_flutter` **không** dùng NetworkExtension (iOS) hay `VpnService` (Android) mà hoạt động thông qua **Windows Service + driver Wintun**:

1. Khi gọi `initialize(interfaceName: 'x3')` và `startVpn(wgQuickConfig: config, ...)`:
   - Plugin ghi file cấu hình `.conf` tạm (ví dụ `x3.conf`).
   - Gọi `wireguard.exe /installtunnelservice <path_to_conf>` để đăng ký và khởi động Windows Service có tên **`WireGuardTunnel$x3`**.
   - Driver **Wintun** tạo card mạng ảo `x3` và cài đặt bảng định tuyến (route) + DNS theo file cấu hình `wg-quick`.
2. Khi gọi `stopVpn()`:
   - Plugin gọi `wireguard.exe /uninstalltunnelservice x3` để dừng và gỡ service.
3. Khi gọi `stage()` / `vpnStageSnapshot`:
   - Plugin truy vấn trạng thái Windows Service `WireGuardTunnel$x3` qua Service Control Manager (SCM).

---

## 2. Xử lý quyền Administrator (UAC) — 2 phương án kiến trúc

Để tạo/xóa Windows Service (`WireGuardTunnel$x3`) và cài driver Wintun, tiến trình thực thi **bắt buộc phải có quyền Administrator**. Có 2 phương án:

### Phương án A — Bật UAC cho `X3VPN.exe` (Nhanh, dùng cho Phase 1 / Beta)

Thêm khối `<trustInfo>` vào `windows/runner/runner.exe.manifest`:

```xml
<trustInfo xmlns="urn:schemas-microsoft-com:asm.v3">
  <security>
    <requestedPrivileges>
      <requestedExecutionLevel level="requireAdministrator" uiAccess="false"/>
    </requestedPrivileges>
  </security>
</trustInfo>
```

- **Ưu điểm:** Không cần viết thêm tiến trình thứ hai; `wireguard_flutter` hoạt động ngay lập tức.
- **Nhược điểm:** Mỗi lần người dùng mở app sẽ hiện hộp thoại UAC ("Do you want to allow this app to make changes to your device?"); tính năng *Khởi động cùng Windows* cần đăng ký qua Task Scheduler (Run with highest privileges) thay vì Registry `HKCU\...\Run` vì Windows chặn app `requireAdministrator` tự chạy ở startup thường.

### Phương án B — Kiến trúc Windows Helper Service (Khuyến nghị cho Production)

Giống cách các app VPN thương mại (Mullvad, ProtonVPN, Tailscale) làm:

1. **Bộ cài (Installer)** cài đặt 1 Windows Service nền (ví dụ `X3VpnDaemon`, chạy dưới quyền `LocalSystem`) chỉ hỏi UAC **1 lần duy nhất lúc cài đặt**.
2. **App Flutter UI (`X3VPN.exe`)** chạy dưới quyền user bình thường (không hỏi UAC).
3. UI giao tiếp với `X3VpnDaemon` qua **Windows Named Pipe** (có kiểm tra ACL để chỉ user local gọi được).
4. `X3VpnDaemon` thực hiện:
   - Bật/tắt `WireGuardTunnel$x3` (dùng `tunnel.dll` / `wireguard.exe`).
   - Giữ đồng hồ hẹn giờ ngắt kết nối (thay luôn `VpnDisconnectScheduler` trên Windows).
   - Tự ngắt tunnel khi nhận lệnh hoặc khi hết hạn Free quota kể cả khi UI đã đóng.

> **Lời khuyên thực tế:** Triển khai **Phương án A ở Phase 1** để toàn bộ team có thể kiểm thử app trên Windows ngay trong tuần đầu. Sau khi ổn định UI, Auth và Billing, mới cân nhắc nâng cấp lên **Phương án B** trước khi phát hành rộng rãi.

---

## 3. Những điều cần chỉnh trong `VpnService` (`lib/core/services/vpn_service.dart`)

### 3.1. Tham số `interfaceName` và `serverAddress`

Hiện tại code đang gọi:

```dart
await wireguard.initialize(interfaceName: 'x3');
await wireguard.startVpn(
  serverAddress: "x3vpn.com",
  wgQuickConfig: config,
  providerBundleIdentifier: "com.x3vpn.x3app.tunnels",
);
```

- Trên Windows, `interfaceName` sẽ trở thành tên adapter mạng và tên service (`WireGuardTunnel$x3`). Giữ nguyên `'x3'` (chỉ dùng chữ/số, không dấu cách, tối đa 32 ký tự).
- `providerBundleIdentifier` chỉ dùng cho iOS, trên Windows plugin sẽ bỏ qua.

### 3.2. Kiểm tra cấu hình `wgQuickConfig` tương thích với Windows

Kiểm tra chuỗi `config.rawConfig` backend trả về từ `FetchDeviceWgConfig`:

- **Bắt buộc hợp lệ với `wireguard-windows`:** `[Interface]` (`PrivateKey`, `Address`, `DNS`, `MTU`) và `[Peer]` (`PublicKey`, `AllowedIPs`, `Endpoint`, `PersistentKeepalive`).
- **Cảnh báo:** Nếu backend chèn các trường chỉ có trên Android (`ExcludedApplications`, `IncludedApplications`) vào `wgQuickConfig`, `wireguard-windows` có thể **từ chối parse config và báo lỗi khởi động service**.
  - **Cách xử lý:** Trên Windows, hoặc lọc bỏ các dòng không hợp lệ trước khi truyền vào `startVpn()`, hoặc thông báo backend không gửi các trường Android-only cho thiết bị Windows.

### 3.3. Đảm bảo `disconnect()` chờ service dừng hẳn

Trên Windows, `wireguard.exe /uninstalltunnelservice x3` có thể trả về trước khi adapter Wintun tháo xong route/DNS. Cần bổ sung vòng polling chờ `stage()` về trạng thái idle (`disconnected` / `noConnection`) tương tự cơ chế đã tối ưu cho iOS:

- Thời gian chờ tối đa ~8 giây, poll mỗi 250ms.
- Trước khi `connect()` mới, nếu `stage()` đang ở trạng thái dừng (`disconnecting`/`exiting`) thì chờ idle rồi mới gọi `startVpn()`.
- Sau khi `stage() == VpnStage.connected`, giữ khoảng nghỉ ngắn (~350–500ms) để bảng định tuyến Windows ổn định trước khi `VpnLogic` gọi `validateVpnConnection()` (`https://myip.x3vpn.com/`).

### 3.4. Kiểm tra quyền Admin trước khi kết nối (nếu dùng Phương án A)

Nếu người dùng chạy bản debug từ IDE không phải Admin, `startVpn()` sẽ thất bại âm thầm hoặc timeout 15 giây. Nên thêm helper (hoặc gọi `net session` / Win32 `IsUserAnAdmin` qua FFI) để phát hiện sớm và hiển thị thông báo yêu cầu chạy bằng quyền Administrator.

### 3.5. Kiểm tra đóng gói DLL của `wireguard_flutter`

Sau khi chạy `flutter build windows --release`, kiểm tra thư mục `build\windows\x64\runner\Release\` phải có đủ:
- `wireguard_flutter_plugin.dll`
- Các binary/DLL mà `wireguard_flutter` sử dụng (`wireguard.exe`, `wintun.dll`, `tunnel.dll` tùy cách plugin đóng gói).
- Nếu thiếu bất kỳ file nào trong bản Release (chạy được ở Debug nhưng sang máy sạch báo lỗi), cần thêm rule `install(FILES ...)` tương ứng vào `windows/CMakeLists.txt`.

---

## 4. Thay thế `VpnDisconnectScheduler` trên Windows

Hiện tại `lib/core/services/vpn_disconnect_scheduler.dart` đang có:

```dart
static Future<bool> schedule(DateTime disconnectAt) async {
  if (!Platform.isAndroid && !Platform.isIOS) return false;
  ...
}
```

Khi dùng Free VPN trên Windows, nếu người dùng tắt app đột ngột (Task Manager) mà không ngắt VPN, Dart `Timer` trong `VpnLogic` sẽ chết theo app. Để giữ nguyên cơ chế tự ngắt đúng giờ:

### Cách làm khi dùng Phương án A (Windows Task Scheduler)

1. Tạo một nhánh `Platform.isWindows` trong `VpnDisconnectScheduler`:
   - `schedule(DateTime disconnectAt)`: tạo một one-time Scheduled Task tên cố định (ví dụ `X3VPN_AutoDisconnect`) chạy lệnh dừng service `WireGuardTunnel$x3` (ví dụ `sc stop WireGuardTunnel$x3` hoặc `wireguard.exe /uninstalltunnelservice x3`) vào đúng thời điểm `disconnectAt` (giờ local).
   - `cancel()`: xóa task `X3VPN_AutoDisconnect` (`schtasks /Delete /TN X3VPN_AutoDisconnect /F`).
2. Khi mở lại app (`_restoreConnectionState()` trong `VpnLogic`), app vẫn đối chiếu `AppSPKey.vpnDisconnectDeadline` và gọi `fetchMe()` để kiểm tra `isFreeVpnOn` như trên mobile.

### Cách làm khi dùng Phương án B (Helper Service)

Gửi `disconnectAtEpochMs` xuống `X3VpnDaemon` qua Named Pipe; daemon tự lưu xuống file cấu hình và kích hoạt timer nội bộ (kể cả khi UI đã đóng).

---

## 5. Xử lý DNS Leak, Kill Switch & Trạng thái Sleep/Shutdown

- **DNS:** WireGuard trên Windows tự chặn DNS leak khi `AllowedIPs = 0.0.0.0/0, ::/0` và có cấu hình `DNS = ...` trong `[Interface]`.
- **Thoát app / Shutdown Windows:**
  - Khi người dùng bấm **Thoát hoàn toàn** từ System Tray: gọi `VpnLogic.disconnect()` (bao gồm `StopFreeVpn` nếu đang dùng Free) trước khi `exit(0)`.
  - Nếu người dùng tắt/restart Windows đột ngột, lần mở máy sau nếu service `WireGuardTunnel$x3` đang cấu hình `Manual` (không `Automatic`) thì sẽ không làm kẹt mạng khi chưa mở app; khi mở app, `_restoreConnectionState()` đồng bộ lại trạng thái thực tế từ hệ thống.
- **Mạng đổi (Wi-Fi ↔ Ethernet / Sleep → Wake):**
  - `connectivity_plus` hỗ trợ Windows; khi cửa sổ nhận sự kiện resume/focus lại, gọi `syncNativeConnectionState()` giống `AppLifecycleState.resumed` trên mobile.
