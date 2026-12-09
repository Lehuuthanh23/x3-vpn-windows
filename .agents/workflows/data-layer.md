# API và model

1. Tìm caller và endpoint thực tế trong lib/data/api/internal_api.dart, controller tương ứng và model; không dùng ApiRoutes placeholder làm contract backend.
2. Dùng ApiService chung (ServiceLocator.api sau init hoặc instance theo code hiện có). Không tạo http/Dio client mới ở View/Logic.
3. Giữ method, header, token, body và cách parse đúng contract hiện hành. Phân biệt HTTP error, lỗi nghiệp vụ, timeout và thiếu dữ liệu.
4. Model response ở lib/data/models; model UI chỉ thuộc feature đặt cạnh feature. Đọc null/default/numeric conversion từ payload và test liên quan trước sửa.
5. Dùng exception/result pattern của caller hiện có; không thêm Either/Retrofit chỉ để giống mẫu.
6. Retry có giới hạn và chỉ khi thao tác an toàn để gửi lại; không tự retry purchase hoặc mutation có thể tạo bản ghi trùng.
7. Test payload/response bất thường và lỗi quan trọng bằng fake client, như test/data/api/api_service_test.dart. Không gọi backend thật trong unit test.
