# Form

Đọc [form-interactions](../rules/form-interactions.md). Tách validation, submit và trạng thái chờ khỏi phần dựng layout; giữ input sau lỗi. Tận dụng CustomTextField/CustomButton nếu API phù hợp.

Với email/OTP, xem LoginLogic và LoginAuthController để giữ resend, social sign-in và route sau đăng nhập. Với server picker/allowlist, đọc [VPN](vpn.md) để giữ selection result và state khi hủy.

Kiểm tra invalid input, submit lặp, lỗi mạng, back khi đang chờ và dispose controller. Không tự thêm preview/dirty guard nếu flow không cần.
