# Thêm module

1. Xác định module là tab Home, named route hay widget con; chọn mẫu ở [references](../references/golden-modules.md).
2. Thêm `<module>_binding.dart`, `<module>_logic.dart`, `<module>_view.dart` trong lib/pages; chỉ thêm model/widget riêng khi cần.
3. API mới: dùng data controller/service và ApiService hiện có, parse response thành model; xem [data-layer](data-layer.md).
4. Logic chứa state và action, xử lý loading/error/request trùng/cancel. Binding inject dependency trước Logic.
5. View render state bằng GetBuilder/Obx, dùng BasePage, AppColors, L10n và widget chung.
6. Đăng ký AppRoutes/AppPages cho route; nếu là tab, bổ sung Home shell và HomeBinding đúng chỗ, không giả định route constant đã có GetPage.
7. Kiểm tra entry point, dispose và đường lỗi theo [verification](verification.md); cập nhật module board nếu thêm module thực sự.
