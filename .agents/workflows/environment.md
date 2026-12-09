# Cấu hình môi trường

SDK theo .fvmrc; package name/dependency/assets theo pubspec.yaml; theme/app setup theo lib/app.dart. Backend hiện được khai báo trong lib/data/api/internal_api.dart và lib/data/api/api_routes.dart, cần kiểm tra caller thực tế trước khi thay URL.

Repo chưa có quy trình flavor/env riêng trong bộ hướng dẫn này. Không giả định có .env, main_dev.dart, FlutterGen hoặc cấu hình của project mẫu. Nếu nhiệm vụ cần tách môi trường, thiết kế trong phạm vi yêu cầu và kiểm tra cả điểm khai báo URL đang được dùng.

Với native config, đọc Android manifest/Gradle và iOS project/entitlements liên quan. Giữ bundle IDs, signing, VPN extension/app group và OAuth/IAP config hiện có khi không được yêu cầu thay.
