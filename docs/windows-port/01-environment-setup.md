# 01. Cài đặt môi trường build & kiểm tra cấu hình Windows

Tài liệu này hướng dẫn thiết lập máy Windows để build và debug ứng dụng X3 VPN từ cùng repository hiện tại.

---

## 1. Yêu cầu phần cứng & hệ điều hành

- **Hệ điều hành:** Windows 10 (64-bit, build 19041+) hoặc Windows 11 (64-bit).
- **Quyền tài khoản:** Tài khoản Windows có quyền **Administrator** (bắt buộc để test tạo/ngắt WireGuard Wintun service).
- **Ổ cứng trống:** Tối thiểu 15–20 GB (Visual Studio Build Tools + Flutter SDK + cache).

---

## 2. Cài đặt công cụ bắt buộc

### 2.1. Visual Studio 2022 (Community hoặc Build Tools)

Cài đặt **Visual Studio 2022** với workload **Desktop development with C++**, và **BẮT BUỘC** tick thêm các thành phần sau trong tab *Individual components*:

- **MSVC v143 - VS 2022 C++ x64/x86 build tools (Latest)**
- **Windows 10/11 SDK** (phiên bản mới nhất)
- **C++ CMake tools for Windows**
- **C++ ATL for latest v143 build tools (x86 & x64)** *(Bắt buộc cho `flutter_secure_storage_windows` — thiếu thành phần này build sẽ báo lỗi `atlstr.h not found`)*
- **NuGet package manager** (nếu plugin cần tải gói phụ thuộc, ví dụ `wireguard_flutter` / Windows SDK packages)

### 2.2. Flutter SDK đúng phiên bản repo

Repo khóa phiên bản Flutter qua `.fvmrc`:

```json
{
  "flutter": "3.44.0"
}
```

Cài đặt FVM trên Windows (hoặc tải đúng Flutter `3.44.0`):

```powershell
# Nếu dùng FVM
fvm install 3.44.0
fvm use 3.44.0

# Bật target Windows desktop
fvm flutter config --enable-windows-desktop

# Kiểm tra môi trường
fvm flutter doctor -v
```

Đảm bảo mục **Visual Studio - develop Windows apps** trong `flutter doctor -v` hiển thị dấu tích xanh `[✓]`.

### 2.3. Git & Symlinks (Developer Mode)

Flutter Windows sử dụng symlink trong `windows/flutter/ephemeral/.plugin_symlinks/`. Trên Windows, hãy bật **Developer Mode**:

- Mở **Settings → System → For developers → Developer Mode → On**.
- Nếu không bật Developer Mode, lệnh `flutter pub get` hoặc `flutter build windows` sẽ báo lỗi tạo symlink khi không chạy bằng quyền Admin.

---

## 3. Kiểm tra cấu trúc `windows/` hiện có trong repo

Thư mục `windows/` đã tồn tại sẵn với các điểm cần lưu ý:

| File | Trạng thái hiện tại | Ghi chú |
|---|---|---|
| `windows/CMakeLists.txt` | `BINARY_NAME` là `X3VPN`, dùng `cxx_std_17` | Kiểm tra `PLUGIN_BUNDLED_LIBRARIES` để đảm bảo DLL của WireGuard được copy vào thư mục output |
| `windows/runner/main.cpp` | Mở cửa sổ `1280x720`, tiêu đề `X3VPN`, `SetQuitOnClose(true)` | Sẽ cần thêm Single Instance Mutex và chỉnh kích thước/icon ở Phase 4 |
| `windows/runner/runner.exe.manifest` | DPI `PerMonitorV2`, hỗ trợ Windows 10/11 | Chưa có `<requestedExecutionLevel>` (xem [03-vpn-core-and-wireguard.md](./03-vpn-core-and-wireguard.md)) |
| `windows/runner/resources/app_icon.ico` | Đã có file icon | Có thể sinh lại từ `assets/icon/x3appIcon.png` bằng `flutter_launcher_icons` (đã cấu hình sẵn block `windows:` trong `pubspec.yaml`) |
| `windows/flutter/generated_plugins.cmake` | Đã liệt kê `connectivity_plus`, `flutter_secure_storage_windows`, `share_plus`, `url_launcher_windows`, `wireguard_flutter` | Tự động cập nhật mỗi lần `flutter pub get` trên Windows |

---

## 4. Chạy thử build lần đầu (Smoke Test)

> **Lưu ý trước khi chạy:** Ở trạng thái hiện tại, `PurchaseProvider` khởi tạo ngay trong `AppBinding` có thể ném lỗi trên Windows vì `in_app_purchase` không hỗ trợ Windows, và `plugins/flutter_speed_test_plus` chưa khai báo platform `windows`. Hãy hoàn thành **Phase 0** trong [02-roadmap-and-phases.md](./02-roadmap-and-phases.md) trước khi chạy smoke test dài hạn.

```powershell
# Lấy dependencies
fvm flutter pub get

# Chạy ở chế độ debug trên Windows (mở PowerShell với quyền Administrator để test VPN)
fvm flutter run -d windows
```

Để sinh lại icon Windows từ `pubspec.yaml`:

```powershell
fvm dart run flutter_launcher_icons
```

---

## 5. Cấu hình khuyên dùng cho lập trình song song (macOS + Windows)

- **macOS:** Tiếp tục dùng để phát triển & build iOS + Android.
- **Windows (máy thật hoặc VM Parallels/VMware/Cloud Runner):** Dùng để build, test Wintun/WireGuard thực tế, test UAC/Service và đóng gói installer.
- **CI/CD (GitHub Actions / GitLab CI):** Nên thêm job `windows-latest` chạy:
  1. `flutter pub get`
  2. `flutter analyze`
  3. `flutter test`
  4. `flutter build windows --release`
  Điều này giúp đảm bảo code sửa cho Android/iOS không vô tình làm hỏng bản build Windows (và ngược lại).
