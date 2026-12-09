import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x3vpn/app/enum/enum.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/notifiers/theme/theme_notifiers.dart';
import 'package:x3vpn/core/theme/app_colors.dart';

class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  String _label(BuildContext context, AppThemeMode mode) {
    final l10n = AppLocalizations.of(context);
    return switch (mode) {
      AppThemeMode.light => l10n.themeLight,
      AppThemeMode.dark => l10n.themeDark,
      AppThemeMode.system => l10n.themeSystem,
    };
  }

  IconData _icon(AppThemeMode mode) => switch (mode) {
        AppThemeMode.light => Icons.light_mode_rounded,
        AppThemeMode.dark => Icons.dark_mode_rounded,
        AppThemeMode.system => Icons.brightness_auto_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final notifier = Get.find<ThemeNotifier>();
    final theme = Theme.of(context);
    return Obx(() {
      final selected = notifier.themeMode;
      return PopupMenuButton<AppThemeMode>(
        initialValue: selected,
        onSelected: notifier.setThemeMode,
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        itemBuilder: (context) => AppThemeMode.values
            .map(
              (mode) => PopupMenuItem<AppThemeMode>(
                value: mode,
                child: Row(
                  children: [
                    Icon(_icon(mode),
                        size: 20,
                        color: mode == selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_label(context, mode))),
                    if (mode == selected)
                      Icon(Icons.check_rounded,
                          size: 19, color: context.appColors.cyan),
                  ],
                ),
              ),
            )
            .toList(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon(selected), color: theme.colorScheme.primary, size: 20),
            const SizedBox(width: 8),
            Text(_label(context, selected),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                )),
            const SizedBox(width: 2),
            Icon(Icons.expand_more_rounded,
                color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      );
    });
  }
}
