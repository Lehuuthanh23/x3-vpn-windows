import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/widgets/base_page.dart';

import '../../core/theme/modern_colors.dart';

class DirectContactScreen extends StatelessWidget {
  const DirectContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;

    return BasePage(
      showLeading: true,
      title: l10n.contactWithoutTicket,
      backgroundColor: colors.pageBottom,
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: colors.pageGradient),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const SizedBox(height: 12),
            const _GlowIcon(icon: Icons.mail_outline_rounded),
            const SizedBox(height: 28),
            Text(
              l10n.contactUsDirectlyThrough,
              style: GoogleFonts.poppins(
                color: colors.textPrimary,
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: ModernColors.surfacePremium,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: colors.separator),
              ),
              child: Column(
                children: [
                  _ContactChannel(
                    icon: Icons.mail_outline_rounded,
                    title: l10n.emailSupport,
                    subtitle: l10n.supportEmail,
                    onTap: () =>
                        launchUrl(Uri.parse('mailto:${l10n.supportEmail}')),
                  ),
                  Divider(height: 1, indent: 68, color: colors.separator),
                  _ContactChannel(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: l10n.liveChat,
                    subtitle: l10n.available247,
                    onTap: () => launchUrl(Uri.parse('https://x3vpn.com')),
                  ),
                  Divider(height: 1, indent: 68, color: colors.separator),
                  _ContactChannel(
                    icon: Icons.phone_outlined,
                    title: l10n.phoneSupport,
                    subtitle: l10n.supportPhone,
                    onTap: () => launchUrl(
                      Uri.parse('tel:${l10n.supportPhone.replaceAll('-', '')}'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactChannel extends StatelessWidget {
  const _ContactChannel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ModernColors.surfaceIconCircle,
              ),
              child: Icon(icon, color: ModernColors.accentSecondary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: colors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      color: colors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _GlowIcon extends StatelessWidget {
  const _GlowIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Container(
        width: 132,
        height: 132,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.card,
          border: Border.all(
            color: colors.primary.withValues(alpha: .7),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: .45),
              blurRadius: 28,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary,
            ),
            child: Icon(icon, color: Colors.white, size: 34),
          ),
        ),
      ),
    );
  }
}
