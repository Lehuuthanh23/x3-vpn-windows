# UI dùng chung

App hiện ép ThemeMode.dark trong `lib/app.dart`, dùng font GoogleSansFlex và AppColors ThemeExtension. Dùng `context.appColors` cho màu semantic; không tự đổi theme mode khi sửa một màn hình.

Ưu tiên `lib/widgets/base_page.dart`, custom_button.dart, custom_text_field.dart, custom_app_bar.dart và các tiện ích trong `lib/widgets/shared/` (CustomBottomSheet, CustomDialog, LoadingDialog, snackbar, navigation bar). Đọc signature trước khi dùng; không lấy tên widget từ project mẫu.

- BasePage quản lý scaffold, app bar, safe area và insets; tránh bọc scaffold/padding hai lần.
- Widget riêng VPN ở `lib/pages/vpn/widgets/`; thành phần profile ở `lib/pages/profile/components/`. Chỉ đưa lên widgets chung khi có ý nghĩa tái sử dụng.
- Giữ scale/layout đang dùng qua ResponsiveConfig nếu phù hợp; kiểm tra màn hình nhỏ, text scale và bàn phím.
- Bản tiếng Arabic cần Directionality/EdgeInsetsDirectional khi layout phụ thuộc hướng đọc.
- Loading/modal phải đóng đúng overlay của tác vụ, tránh pop nhầm route hoặc modal khác. Tham khảo test loading_dialog.
