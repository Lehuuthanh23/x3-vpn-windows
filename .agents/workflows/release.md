# Chuẩn bị phát hành

Chỉ dùng khi nhiệm vụ yêu cầu build/release. Đọc pubspec version, .fvmrc và platform config tại thời điểm làm; không dùng version/identifier của mẫu.

Chạy verification phù hợp, kiểm tra assets/font/local plugin và cấu hình VPN, entitlement, signing, OAuth, IAP cho target. Dùng lệnh build target được yêu cầu (ví dụ fvm flutter build apk hoặc fvm flutter build ios --no-codesign để kiểm tra compile iOS khi phù hợp).

Kiểm tra thiết bị cho tunnel/background/resume, login và purchase/restore sandbox nếu ảnh hưởng. Build thành công không đồng nghĩa đã test giao dịch hoặc kết nối VPN. Không tự upload store, đổi signing/bundle ID hoặc bump version ngoài phạm vi được giao.
