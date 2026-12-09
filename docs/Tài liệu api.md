
API mới: chia sẻ gói PRIVATE và lọc server theo tier
Quy ước chung
* Mọi API là POST, body JSON (Connect RPC). Header: Authorization: Bearer <accessToken>, Content-Type: application/json.
* Thành công khi error.code == "ERROR_CODE_SUCCESS". Lỗi nghiệp vụ vẫn trả HTTP 200, xem error.code và error.message.
* idSubscription và idUser là UUID dạng hex 32 ký tự, không có dấu gạch.
* Trường int64 trong response trả về dạng chuỗi (ví dụ "3"). Trường bằng 0 hoặc false có thể bị bỏ khỏi JSON, nên client cần tự dùng giá trị mặc định.
Khái niệm
* Gói PRIVATE có maxMember > 0: người mua (chủ gói) thêm được người khác vào dùng chung, theo email tài khoản x3vpn đã đăng ký.
* maxDevice là số thiết bị của mỗi người: chủ và từng thành viên có quota riêng.
* Thành viên dùng gói như chủ: thêm thiết bị, đổi server, lấy WG config. Nhưng thành viên không được gia hạn, đổi tên gói hay quản lý thành viên.



A. API mới (3 API)
1. /subscription.v1.CustomerSubscriptionService/FetchSubscriptionMember
Lấy danh sách thành viên. Chỉ chủ gói gọi được.
Request:
{ "idSubscription": "01a24eaa925b77e5acc2e841e45860d0" }
Response:
{
  "error": { "code": "ERROR_CODE_SUCCESS" },
  "members": [
    { "idUser": "01a24ebc6d9e7a26a4dab9e2f282702a",
      "email": "a@example.com",
      "createdAt": "1796617347",
      "deviceCount": "1" }
  ],
  "maxMember": "3"
}
2. /subscription.v1.CustomerSubscriptionService/AddSubscriptionMember
Chủ gói thêm thành viên theo email. Server tự bỏ khoảng trắng thừa và không phân biệt hoa/thường.
Request:
{ "idSubscription": "01a24eaa925b77e5acc2e841e45860d0", "email": "a@example.com" }
Response:
{
  "error": { "code": "ERROR_CODE_SUCCESS" },
  "member": { "idUser": "01a24ebc...", "email": "a@example.com", "createdAt": "1796617347" }
}
3. /subscription.v1.CustomerSubscriptionService/RemoveSubscriptionMember
* Chủ gói gỡ thành viên: gửi idUser của thành viên đó.
* Thành viên tự rời gói: bỏ trống idUser (hoặc không gửi trường này).
* Thiết bị của người bị gỡ trên gói đó ngừng hoạt động ngay.
Request:
{ "idSubscription": "01a24eaa925b77e5acc2e841e45860d0", "idUser": "01a24ebc6d9e7a26a4dab9e2f282702a" }
Response:
{ "error": { "code": "ERROR_CODE_SUCCESS" } }
Mã lỗi của 3 API trên
error.code	Khi nào	Gợi ý hiển thị
ERROR_CODE_AUTH_USER_NOT_EXIST	Email chưa có tài khoản x3vpn; hoặc khi gỡ: user không phải thành viên	"Email này chưa đăng ký x3vpn"
ERROR_CODE_SUBSCRIPTION_EXIST	Người này đã là thành viên	"Người này đã là thành viên"
ERROR_CODE_SUBSCRIPTION_REACHED_MAX_DEVICE	Đã đủ maxMember (dùng lại mã cũ)	"Gói đã đủ số người chia sẻ"
ERROR_CODE_AUTH_PERMISSION_DENY	Gói không cho chia sẻ (không phải PRIVATE hoặc maxMember = 0)	"Gói này không hỗ trợ chia sẻ"
ERROR_CODE_SUBSCRIPTION_NOT_EXIST	Người gọi không phải chủ gói, hoặc gói đã hết hạn / không tồn tại	"Bạn không có quyền quản lý gói này"
ERROR_CODE_INVALID_REQUEST	Email sai định dạng, tự thêm chính mình, hoặc thiếu idSubscription	"Email không hợp lệ"


B. API cũ có thêm trường trong response
4. /subscription.v1.CustomerSubscriptionService/FetchSubscription
* Danh sách giờ gồm cả gói người khác chia sẻ cho mình.
* Mỗi phần tử trong subscription[] có thêm 2 trường:
Trường	Kiểu	Ý nghĩa
isOwner	bool	true: mình là chủ gói. false (hoặc không có trường): gói được chia sẻ
maxMember	int64 (chuỗi)	Lớn hơn 0 thì gói cho phép chia sẻ
	•	currentDevice / maxDevice là của riêng người gọi.
Gợi ý UI:
* isOwner = true và maxMember > 0: hiện nút "Quản lý thành viên" (gọi API 1, 2, 3).
* isOwner = false: hiện nhãn "Được chia sẻ" và nút "Rời gói" (API 3, bỏ trống idUser). Ẩn gia hạn, đổi tên và redeem code vào gói này.
Ví dụ một phần tử:
{ "idSubscription": "01a24eaa...", "idPlan": "01a21ae8...", "name": "Private Business",
  "expiredAt": "1799208131", "currentDevice": "1", "maxDevice": "5",
  "isOwner": true, "maxMember": "3" }
5. /plan.v1.CustomerPlanService/FetchPlan
* Mỗi plan có thêm maxMember (int64, chuỗi), dùng để hiển thị ở màn mua gói, ví dụ "Private · 3 người · 2 thiết bị/người".
* Lọc gói Private: {"planType": "VPN_TIER_PRIVATE"}.



C. API cũ có thêm trường tuỳ chọn trong request (tương thích ngược)
6. /subscription.v1.CustomerSubscriptionService/FetchAvailableServerOfCountry
{ "idCountry": "1", "idSubscription": "01a24eaa925b77e5acc2e841e45860d0" }
* Có idSubscription: chỉ trả node đúng tier của gói đó (FREE / PREMIUM / PRIVATE). Nên luôn truyền gói đang dùng, vì user có thể giữ nhiều gói khác tier.
* Bỏ trống: hành vi cũ (gộp tier của mọi gói).
* idSubscription không thuộc user hoặc đã hết hạn: ERROR_CODE_SUBSCRIPTION_NOT_EXIST.
7. /subscription.v1.CustomerSubscriptionService/FetchAvailableCountry
{ "idSubscription": "01a24eaa925b77e5acc2e841e45860d0" }
* Cùng luật như API 6: totalServer của mỗi quốc gia chỉ đếm node đúng tier. Bỏ trống thì như cũ.



D. Hành vi đổi, không cần sửa API nhưng cần biết
* Thành viên gọi được AddSubscriptionDevice, RemoveSubscriptionDevice, ChangeServer, FetchSubscriptionDevice, FetchDeviceWgConfig, allow-app… trên gói được chia sẻ, giống chủ gói. Mỗi người chỉ thấy và quản lý thiết bị của chính mình.
* Thành viên gọi UpdateSubscription (đổi tên) trên gói được chia sẻ: nhận ERROR_CODE_SUBSCRIPTION_NOT_EXIST.
* Gia hạn và redeem code vào gói được chia sẻ: chỉ chủ gói làm được.
* Chủ gói xoá tài khoản: mọi thành viên bị gỡ và thiết bị của họ bị ngắt. Lần gọi FetchSubscription tiếp theo sẽ không còn gói đó.
* Thành viên bị gỡ hoặc gói hết hạn: gói biến mất khỏi FetchSubscription của thành viên. App nên xử lý trường hợp subscription đang chọn không còn trong danh sách.



Swagger đầy đủ, kèm example body: <API_HOST>/api-docs/openapi.json.


