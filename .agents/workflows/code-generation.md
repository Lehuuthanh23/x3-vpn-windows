# Sinh code có điều kiện

pubspec có build_runner/json_serializable nhưng source hiện không khai báo JsonSerializable/part g.dart cho model đang dùng. Không chạy generation mặc định sau mỗi lần sửa.

- Chỉ dùng `fvm dart run build_runner build --delete-conflicting-outputs` khi thay source có annotation/generator thực sự được cấu hình; đọc diff output.
- Localization đang là Dart viết tay: sửa trực tiếp contract và 5 implementation; không chạy intl_utils/gen-l10n.
- Các part file của VPN là source widget viết tay, không phải output generator.
- Tên `.g.dart` riêng lẻ không đủ chứng minh một pipeline đang hoạt động; kiểm tra nội dung và source sinh tương ứng trước thao tác.
- `fvm dart run flutter_launcher_icons` chỉ khi có yêu cầu đổi icon và cấu hình target đã hợp lệ; không tự sinh icon/splash khi refactor module.
