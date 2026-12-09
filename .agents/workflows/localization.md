# Thêm hoặc sửa bản dịch

1. Đọc [localization rule](../rules/localization.md), tìm key tương tự trước khi thêm.
2. Sửa contract trong lib/core/localization/app_localizations.dart và 5 file en/vi/ar/zh/th.
3. Đồng bộ placeholder, số lượng/kiểu tham số và ý nghĩa; không để bản dịch trống hoặc TODO.
4. UI đọc L10n.of(context); kiểm tra đổi locale, text dài, số/đơn vị và RTL Arabic.
5. Format các file thay đổi và analyze. Các file này viết tay; không chạy generator từ mẫu.
