# Form và tương tác

Áp dụng cho email/OTP, tài khoản, lựa chọn server và allowlist; không áp workflow CRUD bán hàng của mẫu.

- Validate trước submit, hiển thị lỗi có thể hiểu được và giữ input khi request thất bại.
- Chặn tap lặp khi đang submit; phân biệt loading khi gửi OTP, xác thực và gửi lại.
- Controller/focus thuộc owner rõ ràng và được dispose; không tạo trong build.
- Form hiện có thể giữ TextEditingController trong Logic (login); không đổi ownership cơ học nếu không cần refactor.
- Dùng modal chung cho confirm, selection và thông báo. Chỉ đóng/điều hướng sau khi thao tác đạt điều kiện thành công thật.
- Chỉ thêm dirty-state guard hoặc preview khi nghiệp vụ cần, không buộc mọi form đi qua màn review.
- Với thay đổi allowlist lạc quan, lỗi API phải trả state về đúng trước đó; giữ trạng thái loading theo item nếu cho phép thao tác nhiều item.
