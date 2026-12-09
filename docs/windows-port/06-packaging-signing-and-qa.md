# 06. Đóng gói, Ký số (Code Signing), QA đa nền tảng & Troubleshooting

Tài liệu này bao gồm quy trình build phát hành cho Windows, tạo bộ cài chuẩn, ký số để tránh Windows SmartScreen, và bộ checklist kiểm thử song song cả 3 nền tảng (Windows, Android, iOS).

---

## 1. Build bản Release cho Windows

Chạy trên máy Windows đã cấu hình theo [01-environment-setup.md](./01-environment-setup.md):

```powershell
# Kiểm tra định dạng và phân tích tĩnh
fvm flutter analyze
fvm flutter test

# Build bản Release x64
fvm flutter build windows --release
```

Sản phẩm đầu ra nằm tại:
```text
build\windows\x64\runner\Release\
├── X3VPN.exe
├── flutter_windows.dll
├── connectivity_plus_plugin.dll
├── flutter_secure_storage_windows_plugin.dll
├── share_plus_plugin.dll
├── url_launcher_windows_plugin.dll
├── wireguard_flutter_plugin.dll
├── (wireguard.exe / wintun.dll / tunnel.dll nếu plugin bundle kèm)
└── data\
    ├── flutter_assets\
    ├── icudtl.dat
    └── app.so
```

> **Kiểm tra bắt buộc:** Copy nguyên thư mục `Release\` sang **một máy Windows sạch** (chưa cài Visual Studio, chưa cài Flutter) để test chạy thử trước khi đóng gói. Nếu thiếu DLL của Visual C++ (`VCRUNTIME140.dll`, `MSVCP140.dll`), cần đóng gói kèm **Visual C++ Redistributable 2015–2022 (x64)** trong bộ cài.

---

## 2. Đóng gói bộ cài Installer

### Lựa chọn 1: Inno Setup (`.exe`) — Khuyên dùng cho app VPN

Inno Setup phù hợp nhất cho ứng dụng VPN vì dễ cấp quyền Admin lúc cài đặt, dễ cài kèm VC++ Redistributable, và dễ dọn dẹp Windows Service khi người dùng gỡ ứng dụng.

Khung script `windows/packaging/x3vpn_setup.iss` tham khảo:

```iss
[Setup]
AppId={{B8A9D5A1-6C7E-4D2E-9F1A-3B5C7D9E1F2A}
AppName=X3 VPN
AppVersion=1.0.5
AppPublisher=X3 VPN
DefaultDirName={autopf}\X3VPN
DefaultGroupName=X3 VPN
OutputDir=..\..\build\installer
OutputBaseFilename=X3VPN-Setup-1.0.5-x64
SetupIconFile=..\runner\resources\app_icon.ico
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
UninstallDisplayIcon={app}\X3VPN.exe

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; Kèm VC++ Redistributable (tải từ Microsoft)
Source: "redist\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{group}\X3 VPN"; Filename: "{app}\X3VPN.exe"
Name: "{autodesktop}\X3 VPN"; Filename: "{app}\X3VPN.exe"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Run]
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Installing Visual C++ Runtime..."
Filename: "{app}\X3VPN.exe"; Description: "{cm:LaunchProgram,X3 VPN}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
; Dọn dẹp sạch tunnel service và scheduled task khi gỡ ứng dụng
Filename: "sc.exe"; Parameters: "stop WireGuardTunnel$x3"; Flags: runhidden; RunOnceId: "StopWgService"
Filename: "sc.exe"; Parameters: "delete WireGuardTunnel$x3"; Flags: runhidden; RunOnceId: "DeleteWgService"
Filename: "schtasks.exe"; Parameters: "/Delete /TN X3VPN_AutoDisconnect /F"; Flags: runhidden; RunOnceId: "DeleteAutoDisconnectTask"
```

### Lựa chọn 2: MSIX (Nếu muốn đưa lên Microsoft Store)

- Có thể dùng package `msix` cho Flutter, nhưng lưu ý **Microsoft Store hạn chế nghiêm ngặt quyền tạo Windows Service / cài driver Wintun** (cần xin restricted capability `allowElevation` / `runFullTrust`). Vì vậy phân phối qua website bằng **Inno Setup `.exe` đã ký số** là con đường thực tế và nhanh nhất cho VPN Windows.

---

## 3. Code Signing (Ký số) — Bắt buộc trước khi phát hành

Nếu không ký số, Windows Defender SmartScreen sẽ hiện màn hình cảnh báo xanh/đỏ (*"Windows protected your PC"*) khiến người dùng khó cài đặt, và driver Wintun dễ bị phần mềm diệt virus chặn.

- **Chứng chỉ khuyên dùng:** **Azure Trusted Signing** (chi phí thấp, tạo uy tín nhanh với SmartScreen) hoặc **EV Code Signing Certificate** (DigiCert / Sectigo).
- **Ký cả 2 bước:**
  1. Ký `build\windows\x64\runner\Release\X3VPN.exe` (và daemon `.exe` nếu dùng Phương án B) **trước** khi đóng gói Inno Setup.
  2. Ký file cài đặt `X3VPN-Setup-<version>-x64.exe` **sau** khi Inno Setup build xong.
- Lệnh ký bằng `signtool.exe` (trong Windows SDK):
  ```powershell
  signtool sign /fd SHA256 /tr http://timestamp.digicert.com /td SHA256 /a "build\installer\X3VPN-Setup-1.0.5-x64.exe"
  ```

---

## 4. Checklist QA song song 3 nền tảng (Windows / Android / iOS)

Mỗi khi hoàn tất một Phase hoặc trước mỗi bản release, kiểm tra đủ các mục sau:

### 4.1. Khởi động & Tài khoản
- [ ] Mở app lần đầu trên máy sạch → tự `GuestLogin` thành công, không crash `PurchaseProvider`.
- [ ] Mở thử 2 lần shortcut trên Windows → chỉ có 1 cửa sổ, cửa sổ cũ được đưa lên trước.
- [ ] Đăng nhập bằng **Email OTP** thành công trên cả 3 nền tảng.
- [ ] Đăng nhập bằng **Google Sign-In**: Android/iOS dùng native, Windows mở trình duyệt OAuth PKCE và quay lại app thành công.
- [ ] Đang kết nối VPN bằng tài khoản Free rồi bấm Đăng nhập → hiện dialog xác nhận ngắt VPN, gọi `StopFreeVpn`, ngắt tunnel rồi mới login.
- [ ] Đăng xuất → ngắt VPN, xóa token, quay về chế độ Guest sạch.

### 4.2. VPN & Free Quota
- [ ] Kết nối VPN trên gói Free → IP đổi đúng server, `StartFreeVpn` thành công, đặt lịch tự ngắt.
- [ ] Đang kết nối nhanh tay bấm ngắt trong lúc `ValidateVpnIp` đang chạy → `StopFreeVpn` retry đến khi thành công, không kẹt phiên.
- [ ] Hết quota Free trong ngày (`ERROR_CODE_SUBSCRIPTION_FREE_QUOTA_EXCEEDED`) → ngắt tunnel và hiện dialog thông báo rõ ràng.
- [ ] Kết nối gói Premium → đổi quốc gia/server, hiển thị đúng tên thiết bị `Windows PC` trong danh sách thiết bị.
- [ ] Đang kết nối gói A → chuyển sang gói B trong dialog chọn gói → hiện dialog cảnh báo ngắt VPN, ngắt xong mới chuyển gói và nạp lại danh sách server.
- [ ] Connect → Đóng cửa sổ (ẩn xuống System Tray) → VPN vẫn chạy bình thường.
- [ ] Thoát hoàn toàn từ System Tray → ngắt VPN sạch, mạng Windows truy cập internet bình thường.
- [ ] Connect → Kill bằng Task Manager → Mở lại app → nhận diện đúng trạng thái tunnel đang bật → Disconnect → Connect lại không bị treo.

### 4.3. Gói cước, Chia sẻ & Công cụ mạng
- [ ] Màn Gói cước trên Windows không crash IAP, hiển thị đúng danh sách gói & mở Web Checkout / Redeem Code được.
- [ ] Gói Owner (`maxMember > 0`) mở được dialog **Quản lý thành viên** (xem, thêm theo email, gỡ thành viên).
- [ ] Gói được chia sẻ (`isOwner == false`) hiện nhãn **Được chia sẻ** và nút **Rời gói**.
- [ ] IP Check và Speed Test chạy ổn định trên Windows (cả lúc bật và tắt VPN).
- [ ] Chuyển đổi đủ 5 ngôn ngữ (`en`, `vi`, `ar`, `zh`, `th`) trên Windows, không thiếu key, không vỡ layout (đặc biệt RTL với tiếng Ả Rập `ar`).

### 4.4. Kiểm thử hồi quy Mobile (không bị ảnh hưởng bởi code Windows)
- [ ] `flutter analyze` không phát sinh lỗi mới.
- [ ] `flutter test` pass (bao gồm `test/data/api/api_service_test.dart`, `subscription_api_test.dart`, `subscription_api_models_test.dart`).
- [ ] Android & iOS vẫn build, IAP vẫn hoạt động, Google/Apple Sign-In không thay đổi hành vi.

---

## 5. Xử lý lỗi thường gặp khi build/chạy trên Windows

| Lỗi gặp phải | Nguyên nhân | Cách khắc phục |
|---|---|---|
| `atlstr.h: No such file or directory` | Thiếu thành phần C++ ATL khi build `flutter_secure_storage_windows` | Mở Visual Studio Installer → Modify → Individual components → cài **C++ ATL for latest v143 build tools (x86 & x64)** |
| `Building with plugins requires symlink support` | Windows chưa bật Developer Mode | Settings → System → For developers → bật **Developer Mode** |
| `startVpn()` timeout 15 giây hoặc không tạo được adapter `x3` | Chạy `X3VPN.exe` không có quyền Administrator, hoặc config có trường Android-only | Chạy PowerShell/IDE bằng **Run as Administrator** (hoặc bật `requireAdministrator` trong manifest); kiểm tra log Event Viewer của Windows cho service `WireGuardTunnel$x3` |
| `MissingPluginException` ngay khi mở app | `PurchaseProvider` gọi `InAppPurchase.instance` trên Windows | Kiểm tra lại guard `!AppPlatform.supportsNativeIap` trong `lib/core/services/in_app_purchase.dart` |
| `MissingPluginException` khi bấm Google Sign-In | Chưa phân nhánh sang `WindowsGoogleAuthService` | Kiểm tra `AppPlatform.supportsNativeGoogleSignIn` trong `LoginLogic.loginWithGoogle` |
| Mở trên máy Windows khác báo thiếu `VCRUNTIME140.dll` | Máy đích chưa có VC++ Runtime | Đóng gói kèm `vc_redist.x64.exe` trong Inno Setup |
| Mạng Windows mất internet sau khi app crash | Service `WireGuardTunnel$x3` vẫn chạy nhưng peer đã hết hạn | Mở PowerShell Admin chạy `sc stop WireGuardTunnel$x3` và `sc delete WireGuardTunnel$x3`; kiểm tra lại luồng cleanup khi thoát app |
