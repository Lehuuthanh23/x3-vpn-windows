# Gói cước và in-app purchase

Luồng UI chính: lib/pages/purchase_package → PurchasePackageLogic → PurchaseProvider trong lib/core/services/in_app_purchase.dart (AppBinding đăng ký permanent). Đọc thêm subscription_polling_service.dart, model purchase_validation và caller trong internal_api trước sửa.

- Không tạo purchase stream listener ở mỗi View hoặc thêm IAPService/RevenueCat thành luồng thứ hai chỉ vì có file. Kiểm tra reference; purchases_flutter hiện bị comment trong pubspec.
- Giữ mapping sản phẩm store ↔ package backend, giá/currency từ nguồn đúng và khác biệt nền tảng.
- Phân biệt pending, purchased, restored, canceled, error; giữ chống xử lý transaction trùng, backend validation, completePurchase và refresh subscription theo flow thực tế.
- Không cấp quyền premium chỉ dựa vào tap mua hoặc callback UI; phải giữ điều kiện xác minh đang dùng.
- Không restore/poll vô hạn hoặc tự restore mỗi lần build. Khi rời tài khoản, kiểm tra cleanup polling/state theo owner.
- Kiểm tra mua thành công, hủy, pending, lỗi verify, callback lặp và restore bằng sandbox khi có điều kiện. Unit test không thực hiện giao dịch thật.
