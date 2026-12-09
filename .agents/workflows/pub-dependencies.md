# Pub dependencies

Đọc pubspec.yaml và pubspec.lock trước khi đổi package. Chỉ thêm dependency khi API hiện có không đáp ứng yêu cầu; không mang package của mẫu sang.

Dùng fvm flutter pub get sau sửa, kiểm tra diff pubspec.lock và platform config. flutter_speed_test_plus là dependency path cần được giữ. Nếu nâng plugin native, kiểm tra SDK minimum và build của target bị ảnh hưởng. Không nâng toàn bộ dependency để xử lý một lỗi đơn lẻ.
