# Điều hướng

1. Thêm constant trong lib/routes/app_routes.dart nếu cần.
2. Thêm GetPage cùng Binding trong lib/routes/app_pages.dart cho màn độc lập.
3. Dùng AppNavigator.to/replace/resetTo/back hoặc facade có sẵn; chọn replace/reset chỉ khi cần thay history.
4. Arguments/result nên là dữ liệu rõ type; xem ServerSelectionArguments và openServerSelection trả VpnLocation. Xử lý null khi back/cancel.
5. HomeLogic.changeSection đổi tab; AppRoutes.vpnScreen hiện là section của Home, không có GetPage VPN độc lập. Không tự gọi named route cho mọi constant.
6. Kiểm tra nút back và dependencies ở cả route và tab. Không truyền controller/service trong arguments.
