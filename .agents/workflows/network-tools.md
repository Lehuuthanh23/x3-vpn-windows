# IP check và speed test

IP check: IpCheckBinding → IpCheckLogic → IpCheckController. Giữ request guard, lỗi timeout, state tiến trình và isClosed check.

Speed test: lib/pages/speed_test với SpeedTestService trong speed_test_logic.dart; pubspec trỏ tới plugin local plugins/flutter_speed_test_plus, sử dụng MultiStreamSpeedTest.

- Giữ generation guard để callback của lần đo cũ không ghi đè lần retry mới.
- Giữ các phase ping/download/upload, progress trong miền 0–100 và đơn vị ping ms, tốc độ Mbps.
- Stop/retry/rời màn hình phải cancel đúng tác vụ. SpeedTestScreen.dispose hiện gọi cancelSpeedTest với notify: false.
- Không dùng số liệu mô phỏng thay kết quả đo thật; phân biệt canceled và failed trong hành vi UI.
- Nếu sửa plugin, đọc implementation và pubspec của plugin, kiểm tra riêng test/analyze của plugin khi phù hợp; không chỉnh example hoặc nền tảng ngoài phạm vi.
- Kiểm tra double-start, stop giữa phase, retry nhanh, offline và callback muộn; nêu rõ đo mạng thật nào chưa chạy.
