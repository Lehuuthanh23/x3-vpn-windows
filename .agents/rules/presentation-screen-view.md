# Screen, Logic và vòng đời

Screen trong `_view.dart` lấy Logic từ Binding bằng Get.find/GetView/GetBuilder theo code gần nhất. UI sở hữu animation, focus, tab hiển thị cục bộ, haptic, modal và controller thuần giao diện; Logic sở hữu nghiệp vụ, request và state cần chia sẻ.

Không bắt buộc data-only View hoặc Screen-owned Cubit của mẫu cũ. Có thể tách widget nhận props/callback khi giúp tái sử dụng và test.

- Không request, đăng ký dependency hoặc tạo listener trong build.
- Với GetBuilder, gọi update() sau khi state thay đổi; Obx chỉ bọc phần đọc reactive state.
- Kiểm tra mounted trước dùng context sau await, isClosed trước cập nhật Logic đã bị đóng.
- Dispose resource tại owner tạo nó: TextEditingController, AnimationController, timer, worker, StreamSubscription.
- Chống callback cũ bằng generation/request id hoặc cancellation khi có retry, đổi lựa chọn hoặc rời màn hình.
- HomeLogic chỉ giữ tab hiện tại. VpnLogic giữ trạng thái tunnel/account; đổi tab không được reset tunnel.
- Screen speed test hiện cancel tác vụ khi dispose dù Logic có thể còn sống; giữ semantics này.
- Với module được mở cả trong Home và qua route, kiểm tra cả hai đường dependency và vòng đời.
