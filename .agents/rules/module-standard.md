# Chuẩn module và style

Module thông thường nằm ở `lib/pages/<module>/`:

```text
<module>_binding.dart   XxxBinding extends Bindings
<module>_logic.dart     XxxLogic extends GetxController
<module>_view.dart      Screen/widget của module
models/                model riêng khi cần
widgets/ hoặc components/   UI riêng khi cần
```

Giữ tên public class và route của module đang sửa. File `_view.dart` hiện có thể chứa class `XxxScreen`; không bắt buộc thêm một file Screen hay View thứ hai.

- Dùng snake_case cho file, UpperCamelCase cho type, lowerCamelCase cho member, `_` cho private; theo dart format và analysis_options.yaml.
- Ưu tiên import `package:x3vpn/...` giữa các module; giữ `part`/`part of` đang có trong VPN khi tách widget.
- Dùng const/final và type rõ ràng khi phù hợp; tránh dynamic ngoài biên decode JSON hoặc API framework yêu cầu.
- Chọn GetBuilder + update() hoặc Rx + Obx theo state hiện có; không duy trì hai bản state cho cùng một giá trị.
- Loading, empty, success, error và retry/cancel phải có hành vi rõ nếu tính năng cần chúng. Chặn submit/request trùng; không biến lỗi thành dữ liệu thành công giả.
- Tách helper/widget khi có trách nhiệm riêng; không tạo đủ tầng hoặc file rỗng chỉ để khớp sơ đồ.
- Chuỗi UI qua L10n; màu qua context.appColors; điều hướng qua AppNavigator; hạ tầng dùng dependency hiện có.
- Với async dài, xác định owner, điều kiện bỏ qua kết quả cũ và cleanup trước khi viết UI.
