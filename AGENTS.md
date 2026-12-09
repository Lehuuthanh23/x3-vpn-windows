# X3 VPN repository instructions

Trước khi sửa code, đọc [.agents/README.md](.agents/README.md), [kiến trúc](.agents/rules/architecture.md) và [chuẩn module](.agents/rules/module-standard.md); chọn workflow phù hợp với nhiệm vụ.

Repo dùng Flutter/GetX, module Binding → Logic → View trong lib/pages. Giữ kiến trúc, luồng chức năng và vòng đời đang dùng; source/pubspec/.fvmrc là căn cứ khi tài liệu cũ mâu thuẫn. Không tự chuyển sang kiến trúc của project mẫu.

Khi hoàn tất, áp dụng [verification](.agents/workflows/verification.md) theo phạm vi và báo kết quả kiểm tra thực tế. Giữ các thay đổi có sẵn của người dùng.
