#!/usr/bin/env bash
# Build X3VPN.app cho macOS (Release) với automatic signing.
#
# Lưu ý: entitlement `packet-tunnel-provider` là restricted entitlement, nên
# build bắt buộc dùng development profile (không chạy được với ad-hoc
# `CODE_SIGN_IDENTITY="-"`). Chạy script này khi đã:
#   1. Đăng ký Mac này vào team trên developer.apple.com (Devices), hoặc
#      để admin team làm giúp.
#   2. Đăng nhập Xcode với Apple ID thuộc team (mặc định DEVELOPMENT_TEAM
#      trong Runner.xcodeproj là 34SCPWU36Z — đổi trong pbxproj nếu cần).
#
# Cách dùng:  ./macos/build_macos.sh
set -euo pipefail
cd "$(dirname "$0")/.."

# `macos_assemble.sh` (build phase của project) cần biến môi trường
# FLUTTER_ROOT; suy ra từ symlink của FVM nếu chưa set.
if [ -z "${FLUTTER_ROOT:-}" ]; then
  if [ -L .fvm/flutter_sdk ]; then
    FLUTTER_ROOT="$(readlink .fvm/flutter_sdk)"
  else
    echo "Sai: set FLUTTER_ROOT trước khi chạy, ví dụ:" >&2
    echo "  export FLUTTER_ROOT=\$(dirname \$(dirname \$(command -v flutter)))" >&2
    exit 1
  fi
fi
export FLUTTER_ROOT

# Đồng bộ CocoaPods (tương đương bước pod install của `flutter build macos`).
(cd macos && pod install)

xcodebuild \
  -workspace macos/Runner.xcworkspace \
  -scheme Runner \
  -configuration Release \
  -destination "generic/platform=macOS" \
  -allowProvisioningUpdates \
  -derivedDataPath build/macos_derived \
  build

APP="build/macos_derived/Build/Products/Release/X3VPN.app"
echo "Build thành công: $APP"
