# Shared UI

Tìm trong lib/widgets và widget của feature trước khi thêm component. Đọc [shared-widgets](../rules/shared-widgets.md). Chỉ mở rộng API chung khi caller có nhu cầu rõ; UI riêng chức năng để cạnh module.

Giữ tham số cũ hoặc sửa mọi caller liên quan. Nếu thay dialog/loading/navigation, chạy test widget liên quan và kiểm tra overlay lồng nhau, back, SafeArea và keyboard inset.
