# Chuẩn hóa module hiện có

Đọc View, Logic, Binding, caller API và route/tab trước khi sửa. Ghi nhận hành vi cần giữ: request payload, return value, loading/error, state sống qua navigation và cleanup.

Di chuyển đúng phần trách nhiệm đang lẫn: UI → View/widget; state và điều phối → Logic; transport/platform → controller/service. Duy trì API public hoặc cập nhật toàn bộ caller trong phạm vi. Không ép module sang tầng domain, repository, Cubit hoặc đổi tên file hàng loạt.

Đặc biệt giữ singleton VpnLogic, startup không chặn frame đầu, subscription callback deduplication và generation guard của speed test. Tham khảo [presentation](presentation-layer.md), workflow chức năng tương ứng và [verification](verification.md).
