# X3 VPN trên macOS

X3 VPN chạy song song trên **macOS** (bên cạnh Android / iOS / Windows) từ cùng một codebase, dùng chung kiến trúc Flutter/GetX.

## 1. Cách VPN hoạt động trên macOS

Cùng iOS: app dùng `wireguard_flutter` (implementation darwin chia sẻ) gọi
`NETunnelProviderManager` để cấu hình + khởi động tunnel; tunnel chạy trong
**app extension PacketTunnelProvider** riêng (`X3Tunnel.appex`) bundle kèm app.

- Extension: `macos/X3Tunnel/`
  - `PacketTunnelProvider.swift` — copy từ `ios/X3Tunnel/` (đã có nhánh `#if os(macOS)`).
  - `Info.plist` — `NSExtensionPointIdentifier = com.apple.networkextension.packet-tunnel`.
  - `X3Tunnel.entitlements` — `packet-tunnel-provider` + App Group `group.com.x3app.x3vpn`.
  - Bundle ID: `com.x3vpn.x3app.tunnels` (trùng iOS — khác platform nên không xung đột;
    Dart không cần phân nhánh, xem `lib/core/services/vpn_service.dart`).
- Go core (wireguard-go) build bằng target legacy `tun` (make) trỏ vào
  `../ios/Packages/wireguard-apple/Sources/WireGuardKitGo`; Makefile hỗ trợ
  `GOOS_macosx := darwin`, ra `libwg-go.a` fat (arm64 + x86_64).
- `WireGuardKit` link qua Swift Package Manager local
  (`XCLocalSwiftPackageReference` → `../ios/Packages/wireguard-apple`).
- App macOS (`macos/Runner`):
  - Entitlements thêm `packet-tunnel-provider` + App Group (để app quản lý tunnel profile
    và chia sẻ deadline auto-disconnect).
  - `MainFlutterWindow.swift` đăng ký method channel
    `com.x3vpn.app/vpn_disconnect_scheduler` (mirror `ios/Runner/AppDelegate.swift`):
    deadline lưu App Group storage + `sendProviderMessage` tới tunnel.
  - `Info.plist` thêm `GIDClientID` + URL scheme Google (native Google Sign-In trên
    macOS — `AppPlatform.supportsNativeGoogleSignIn` đã bao gồm `isMacOS`).
  - `device_service.dart`: tên thiết bị theo dạng `TênMac (macOS)`.

> **Lưu ý pbxproj (Flutter macOS template):** xcconfig của CocoaPods được include ở
> **project level** (qua `Flutter/Flutter-Release.xcconfig`), nên target mới trong
> `Runner.xcodeproj` kế thừa toàn bộ `OTHER_LDFLAGS` của app. Target `X3Tunnel`
> phải override `OTHER_LDFLAGS = "";` — đừng xóa dòng này khi chỉnh pbxproj.

## 2. Ký app (bắt buộc để VPN hoạt động)

`packet-tunnel-provider` (và `application-groups` trên macOS) là **restricted
entitlements** — Xcode từ chối ký ad-hoc, bắt buộc có Mac development profile.

Một lần duy nhất (trên máy build):

1. Đăng ký Mac vào team (admin team `34SCPWU36Z` — Far East Media LLC):
   developer.apple.com → **Devices** → thêm serial number Mac
   (`system_profiler SPHardwareDataType | grep "Serial Number"`).
2. Đăng nhập Xcode bằng Apple ID thuộc team (đã có sẵn cert
   "Apple Development" trong keychain).
3. Build bằng script (kèm `-allowProvisioningUpdates` để Xcode tự tạo profile):

```bash
./macos/build_macos.sh
```

Sản phẩm: `build/macos_derived/Build/Products/Release/X3VPN.app`.

> `fvm flutter build macos` thường không truyền `-allowProvisioningUpdates`,
> nên dùng `macos/build_macos.sh` làm lệnh build chuẩn cho macOS.

Lần đầu connect VPN: hệ thống hỏi "X3VPN would like to set up a VPN connection"
→ cho phép. Auto-disconnect (free plan) chạy qua tunnel provider, hoạt động cả
khi app đã thoát.

## 3. Chạy thử không cần VPN (verify UI)

Có thể build ad-hoc **tạm thời** bằng cách gỡ entitlement
`com.apple.developer.networking.networkextension` +
`com.apple.security.application-groups` khỏi 3 file:
`macos/Runner/DebugProfile.entitlements`, `macos/Runner/Release.entitlements`,
`macos/X3Tunnel/X3Tunnel.entitlements`, rồi:

```bash
FLUTTER_ROOT=$(readlink .fvm/flutter_sdk) xcodebuild \
  -workspace macos/Runner.xcworkspace -scheme Runner -configuration Release \
  -destination "generic/platform=macOS" build CODE_SIGN_IDENTITY="-"
```

(Build này UI chạy bình thường nhưng tunnel không thể khởi động.)

## 4. Kiểm tra đã thực hiện

- `xcodebuild ... build` (Release, generic Mac): **BUILD SUCCEEDED** — Go core
  `libwg-go.a` (darwin, arm64+x86_64), SPM `WireGuardKit`, compile
  `PacketTunnelProvider.swift`, embed `X3Tunnel.appex` vào `X3VPN.app`, app launch OK.
- `fvm flutter analyze`: 0 error (còn 11 warning có sẵn từ bản HEAD, không do
  thay đổi này).
- `fvm flutter test`: 17/17 passed.
- Chưa verify end-to-end connect VPN trên máy thật — chờ bước đăng ký Mac
  ở mục 2.
