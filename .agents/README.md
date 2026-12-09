# X3 VPN — hướng dẫn làm việc với repo

Bộ hướng dẫn này được chuyển từ mẫu của project khác sang code thực tế của X3 VPN. Giữ cách chia rules / workflows / references / progress / skills; các quy ước bên dưới áp dụng cho phần code mới hoặc đang sửa, không yêu cầu viết lại toàn bộ ứng dụng.

## Bắt đầu

1. Đọc [kiến trúc](rules/architecture.md) và [chuẩn module](rules/module-standard.md).
2. Chọn workflow phù hợp bên dưới; xem [module hiện có](progress/MODULES.md) và [code tham chiếu](references/golden-modules.md).
3. Kiểm tra implementation tại thời điểm sửa. README gốc và GETX_ARCHITECTURE_GUIDE.md có thể chứa thông tin cũ; source, pubspec.yaml và .fvmrc là căn cứ cho hành vi và dependency hiện tại.

## Rules

- [Kiến trúc và luồng dữ liệu](rules/architecture.md)
- [Chuẩn module và style Dart](rules/module-standard.md)
- [Ranh giới hạ tầng](rules/core-boundaries.md)
- [Screen, Logic và vòng đời](rules/presentation-screen-view.md)
- [Theme và widget dùng chung](rules/shared-widgets.md)
- [Form và tương tác](rules/form-interactions.md)
- [Đa ngôn ngữ](rules/localization.md)

## Workflows

| Công việc | Hướng dẫn |
|---|---|
| Chuẩn bị môi trường | [project-bootstrap](workflows/project-bootstrap.md) |
| Thêm / chuẩn hóa module | [new-module](workflows/new-module.md), [refactor-module](workflows/refactor-module.md) |
| API, model, lỗi | [data-layer](workflows/data-layer.md) |
| UI, form, widget | [presentation-layer](workflows/presentation-layer.md), [form-screen](workflows/form-screen.md), [shared-ui](workflows/shared-ui.md) |
| Binding, điều hướng | [dependency-injection](workflows/dependency-injection.md), [routes](workflows/routes.md) |
| Đăng nhập, startup | [authentication](workflows/authentication.md) |
| Tunnel, chọn server, allowlist | [vpn](workflows/vpn.md) |
| Mua / khôi phục gói | [subscription](workflows/subscription.md) |
| Kiểm tra IP / tốc độ | [network-tools](workflows/network-tools.md) |
| Ngôn ngữ | [localization](workflows/localization.md) |
| Package, cấu hình, sinh code | [pub-dependencies](workflows/pub-dependencies.md), [environment](workflows/environment.md), [code-generation](workflows/code-generation.md) |
| Kiểm thử, hoàn tất, phát hành | [testing](workflows/testing.md), [verification](workflows/verification.md), [finish-module](workflows/finish-module.md), [release](workflows/release.md) |

Skill [module-standardize](skills/module-standardize/SKILL.md) gom quy trình thêm/refactor module GetX. Chỉ đọc các workflow liên quan đến nhiệm vụ.

Yêu cầu cụ thể của người dùng quyết định phạm vi. Không tự chuyển kiến trúc, thay backend hoặc triển khai tính năng chỉ vì tài liệu đề cập đến chúng.
