# Kiểm tra thay đổi

Chọn kiểm tra theo phạm vi, chạy tại root với SDK của repo:

```bash
fvm dart format --output=none --set-exit-if-changed <cac-file-dart-da-sua>
fvm flutter analyze
fvm flutter test
```

Thay placeholder bằng file thực tế. Khi chỉ sửa một module, có thể chạy test file liên quan trước; mở rộng khi thay hạ tầng dùng chung. Không format cả repo nếu gây diff ngoài phạm vi.

- UI: kiểm tra route/tab entry, loading/error/empty, back/dispose, locale, keyboard và layout nếu liên quan.
- VPN/IAP/plugin native: kiểm tra thiết bị/target liên quan; báo rõ phần chưa chạy.
- Chỉ sửa tài liệu: kiểm tra đường dẫn/link, tên class, lệnh và mâu thuẫn với source; không cần chạy Flutter test chỉ cho Markdown.
- Kiểm tra git diff --check, scope và thay đổi có sẵn. Nếu analyzer/test lỗi baseline hoặc môi trường, ghi đúng lệnh và lý do, không báo đã pass.
- Không dùng các gate tên entity/package/domain của project mẫu.
