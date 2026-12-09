# Viết UI và Logic

Đọc [quy tắc Screen/Logic](../rules/presentation-screen-view.md). Binding cung cấp Logic, View gọi action và render; code thuần layout nằm ở widget nhỏ.

Giữ state strategy sẵn có của module. Thể hiện loading/empty/error/retry khi phù hợp, chặn thao tác xung đột. Dùng AppColors, L10n, BasePage và shared widgets; giữ trải nghiệm ở Home shell lẫn named route.

Kiểm tra back/rời tab trong lúc chạy tác vụ, callback sau dispose, text dài, Arabic, bàn phím và màn hình nhỏ. Đổi UI không được tự reconnect VPN hoặc tạo purchase listener mới.
