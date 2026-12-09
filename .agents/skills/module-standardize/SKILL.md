---
name: module-standardize
description: >-
  Thêm hoặc refactor module Flutter X3 VPN theo GetX Binding/Logic/View,
  API/service hiện có, AppNavigator, shared UI và localization Dart.
  Dùng khi triển khai hoặc chuẩn hóa module trong repo này.
---

# Chuẩn hóa module X3 VPN

Đọc [handbook](../../README.md), [architecture](../../rules/architecture.md), [module standard](../../rules/module-standard.md) và [code tham chiếu](../../references/golden-modules.md). Chọn workflow liên quan, không đọc toàn bộ tài liệu cho một thay đổi nhỏ.

1. Đọc View, Logic, Binding và caller để xác định module được mở bằng tab, named route hay cả hai; ghi nhận vòng đời và hành vi cần giữ.
2. Dùng [new-module](../../workflows/new-module.md) hoặc [refactor-module](../../workflows/refactor-module.md). Giữ cấu trúc lib/pages và GetxController; không áp kiến trúc của project khác.
3. Nếu có dữ liệu, đọc [data-layer](../../workflows/data-layer.md); tái sử dụng ApiService, data controller và core service hiện có.
4. Đăng ký dependency qua Binding, điều hướng qua AppNavigator; UI dùng BasePage/AppColors/L10n. Xem [presentation](../../rules/presentation-screen-view.md) cho state, cleanup và callback cũ.
5. Với auth, VPN, subscription hoặc network tools, đọc đúng workflow tương ứng được link trong handbook. Bảo toàn singleton tunnel, startup không chặn frame đầu, purchase validation và speed-test cancellation khi chúng liên quan.
6. Nếu thêm text, cập nhật contract localization và cả en/vi/ar/zh/th bằng Dart; không chạy ARB generator. Chỉ chạy code generation khi có source/generator thực sự cần.
7. Kiểm tra theo [verification](../../workflows/verification.md), cập nhật bản đồ module nếu trách nhiệm thay đổi, báo kết quả thực tế theo [finish-module](../../workflows/finish-module.md).

Không mở rộng phạm vi thành migration toàn repo, tự nâng dependency hoặc sửa native config khi nhiệm vụ không cần.
