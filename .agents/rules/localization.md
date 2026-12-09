# Localization

Nguồn dịch hiện là Dart viết tay trong `lib/core/localization/`, không phải ARB được generate.

- API chung: app_localizations.dart.
- Implementation: app_localizations_en.dart, app_localizations_vi.dart, app_localizations_ar.dart, app_localizations_zh.dart, app_localizations_th.dart.
- `l10n.dart` khai báo 5 locale/delegate; UI gọi `L10n.of(context)`.
- Thêm getter/method vào abstract class và đủ 5 implementation; giữ type và placeholder giống nhau.
- Dịch message hiển thị cho người dùng, không dịch endpoint, protocol value hay log kỹ thuật.
- Không chạy intl_utils hoặc gen-l10n cho cấu trúc hiện tại. Không tự thêm ARB song song.
- Không lưu BuildContext dài hạn trong service; ưu tiên map trạng thái/lỗi sang chuỗi ở UI hoặc truyền message theo pattern hiện có.
