import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:x3vpn/routes/app_routes.dart';
import 'package:x3vpn/routes/app_navigator.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/pages/profile/profile_logic.dart';
import '../../../core/theme/modern_colors.dart';
import '../../../widgets/shared/custom_dialog.dart';

class LogoutButton extends StatelessWidget {
  final AppLocalizations l10n;
  final BuildContext buildContext;
  const LogoutButton(
      {super.key, required this.l10n, required this.buildContext});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showLogoutConfirmation(buildContext, l10n),
        borderRadius: BorderRadius.circular(28),
        child: Ink(
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: ModernColors.dangerSurface),
            color: ModernColors.dangerSurface.withValues(alpha: .25),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ModernColors.dangerSurface.withValues(alpha: .15),
                  ),
                  child: const Icon(Icons.logout_rounded,
                      color: ModernColors.dangerOnSurface, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.logout,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ModernColors.dangerOnSurface,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    color: ModernColors.dangerOnSurface),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context, AppLocalizations l) {
    CustomDialog.show<void>(
      context: context,
      title: l.logout,
      message: l.confirmLogout,
      icon: Icons.logout_rounded,
      type: CustomDialogType.error,
      secondaryText: l.cancel,
      primaryText: l.logout,
      onPrimary: (dialogContext) async {
        // CustomDialog uses the root navigator by default. Close its route
        // before starting the asynchronous logout flow; otherwise the login
        // page is pushed above this dialog and it reappears when navigating
        // back from login.
        Navigator.of(dialogContext).pop();

        await Get.find<ProfileLogic>().logout();

        if (!context.mounted) return;
        AppNavigator.to<void>(AppRoutes.loginScreen);
      },
    );
  }
}
