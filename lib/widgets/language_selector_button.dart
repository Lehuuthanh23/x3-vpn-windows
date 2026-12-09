import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/notifiers/locale/locale_notifier.dart';

class LanguageSelectorButton extends StatelessWidget {
  final bool isDark;

  const LanguageSelectorButton({
    super.key,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localeNotifier = Get.find<LocaleNotifier>();

    return PopupMenuButton<String>(
      color: context.appColors.card,
      elevation: 10,
      shadowColor: Colors.black.withOpacity(.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side:
            BorderSide(color: context.appColors.textSecondary.withOpacity(.18)),
      ),
      position: PopupMenuPosition.under,
      offset: const Offset(0, 10),
      // Sửa lỗi logic tại đây
      onSelected: (String langCode) {
        // Gọi trực tiếp Notifier để đặt đúng ngôn ngữ đã chọn
        localeNotifier.setLocale(Locale(langCode));
      },
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            color: Colors.white.withValues(alpha: 0.22)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.language,
              color: context.appColors.cyan,
              size: 20,
            ),
            const SizedBox(width: 4),
            Obx(
              () => Text(
                localeNotifier.locale.languageCode.toUpperCase(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: context.appColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded,
                color: Colors.white, size: 20),
          ],
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'en',
          child: Text('English',
              style: TextStyle(color: context.appColors.textPrimary)),
        ),
        PopupMenuItem(
          value: 'vi',
          child: Text('Tiếng Việt',
              style: TextStyle(color: context.appColors.textPrimary)),
        ),
        PopupMenuItem(
          value: 'ar',
          child: Text('العربية',
              style: TextStyle(color: context.appColors.textPrimary)),
        ),
        PopupMenuItem(
          value: 'zh',
          child: Text('中文（简体）',
              style: TextStyle(color: context.appColors.textPrimary)),
        ),
        PopupMenuItem(
          value: 'th',
          child: Text('ไทย',
              style: TextStyle(color: context.appColors.textPrimary)),
        ),
      ],
    );
  }
}
