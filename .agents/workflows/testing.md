# Kiểm thử

Repo dùng flutter_test. Tham khảo các test hiện có:

- test/data/api/api_service_test.dart: HTTP, timeout/retry bằng client kiểm soát được.
- test/data/models/wireguard_config_response_test.dart: decode cấu hình WireGuard.
- test/pages/home/home_logic_test.dart: state chọn tab.
- test/widgets/loading_dialog_test.dart: vòng đời overlay.
- test/widgets/modern_server_picker_test.dart: hành vi picker.

Dùng fake/injection sẵn có để kiểm tra kết quả quan sát được. Không thêm bloc_test/mocktail chỉ vì mẫu yêu cầu. Chọn test liên quan đến thay đổi; thêm regression test khi sửa lỗi hành vi có thể tái hiện.

Widget test cần Get/theme/localization phù hợp và cleanup registry/resource. Unit test không dùng backend thật, mua gói thật hoặc bật tunnel thật. Native VPN/IAP cần kiểm tra thiết bị/sandbox riêng, không suy ra thành công từ unit test.
