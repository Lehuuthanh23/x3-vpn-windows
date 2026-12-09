import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/services/desktop_window_service.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/utils/app_platform.dart';
import 'package:x3vpn/pages/profile/direct_contact_view.dart';
import 'package:x3vpn/pages/profile/support_ticket_view.dart';
import '../../../core/theme/modern_colors.dart';
import '../account_info_view.dart';

class SettingsSection extends StatefulWidget {
  final AppLocalizations l10n;
  final bool showSubscriptionSwitcher;
  final VoidCallback? onSwitchSubscription;

  const SettingsSection({
    super.key,
    required this.l10n,
    this.showSubscriptionSwitcher = false,
    this.onSwitchSubscription,
  });

  @override
  State<SettingsSection> createState() => _SettingsSectionState();
}

class _SettingsSectionState extends State<SettingsSection>
    with SingleTickerProviderStateMixin {
  bool _isContactExpanded = false;
  bool _launchAtStartup = false;
  bool _launchLoading = false;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    if (AppPlatform.isWindows) {
      _loadLaunchAtStartup();
    }
  }

  Future<void> _loadLaunchAtStartup() async {
    final enabled = await DesktopWindowService.isLaunchAtStartupEnabled();
    if (mounted) setState(() => _launchAtStartup = enabled);
  }

  Future<void> _onLaunchAtStartupChanged(bool value) async {
    setState(() {
      _launchAtStartup = value;
      _launchLoading = true;
    });
    final ok = await DesktopWindowService.setLaunchAtStartup(value);
    if (!mounted) return;
    setState(() {
      _launchLoading = false;
      if (!ok) _launchAtStartup = !value;
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleContactSection() {
    setState(() {
      _isContactExpanded = !_isContactExpanded;
      if (_isContactExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Padding(
        //   padding: const EdgeInsets.only(left: 8, bottom: 8),
        //   child: Text(
        //     l10n.appearance,
        //     style: GoogleFonts.poppins(
        //       fontSize: 18,
        //       fontWeight: FontWeight.w600,
        //       color: Theme.of(context)
        //           .colorScheme
        //           .onSurface
        //           .withValues(alpha: .65),
        //     ),
        //   ),
        // ),
        // Card(
        //   elevation: 0,
        //   shape: RoundedRectangleBorder(
        //     borderRadius: BorderRadius.circular(16),
        //   ),
        //   clipBehavior: Clip.antiAlias,
        //   color: adaptiveCardColor(context),
        //   child: ListTile(
        //     leading: Icon(
        //       Icons.palette_outlined,
        //       color: Theme.of(context).colorScheme.primary,
        //     ),
        //     title: Text(
        //       l10n.theme,
        //       style: const TextStyle(fontWeight: FontWeight.w600),
        //     ),
        //     trailing: const ThemeModeSelector(),
        //   ),
        // ),
        // const SizedBox(height: 24),
        if (AppPlatform.isWindows) ...[
          Padding(
            padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
            child: Text(
              l10n.appSection,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: .65),
              ),
            ),
          ),
          Material(
            color: adaptiveCardColor(context),
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: context.appColors.separator),
              ),
              child: SwitchListTile(
                value: _launchAtStartup,
                onChanged:
                    _launchLoading ? null : _onLaunchAtStartupChanged,
                secondary: _RoundIcon(icon: CupertinoIcons.desktopcomputer),
                title: Text(
                  widget.l10n.launchAtStartup,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.appColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  widget.l10n.launchAtStartupDesc,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: context.appColors.textSecondary,
                  ),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
        Padding(
          padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
          child: Text(
            l10n.supportAndLegal,
            style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color:
                    Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
          ),
        ),
        Material(
          color: adaptiveCardColor(context),
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: context.appColors.separator),
            ),
            child: Column(
              children: [
                SettingsTile(
                    title: widget.l10n.ourCommitment,
                    icon: CupertinoIcons.lock_shield,
                    onTap: () {
                      launchUrl(Uri.parse("https://x3vpn.com/our-commitment"));
                    }),
                Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: context.appColors.separator),
                SettingsTile(
                    title: widget.l10n.termsOfService,
                    icon: CupertinoIcons.doc_text,
                    onTap: () {
                      launchUrl(
                          Uri.parse("https://x3vpn.com/terms-of-service"));
                    }),
                Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: context.appColors.separator),
                SettingsTile(
                    title: widget.l10n.privacyPolicy,
                    icon: CupertinoIcons.hand_raised,
                    onTap: () {
                      launchUrl(Uri.parse("https://x3vpn.com/privacy-policy"));
                    }),
                if (widget.showSubscriptionSwitcher) ...[
                  Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: context.appColors.separator),
                  SettingsTile(
                      title: widget.l10n.switchSubscription,
                      icon: CupertinoIcons.arrow_2_circlepath,
                      onTap: widget.onSwitchSubscription ?? () {}),
                ],
                Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: context.appColors.separator),
                InkWell(
                  onTap: _toggleContactSection,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        _RoundIcon(icon: CupertinoIcons.chat_bubble_2),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.l10n.contactUs,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: context.appColors.textPrimary,
                            ),
                          ),
                        ),
                        RotationTransition(
                          turns:
                              Tween(begin: 0.0, end: 0.5).animate(_animation),
                          child: Icon(
                            Icons.expand_more_rounded,
                            color: context.appColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizeTransition(
                  sizeFactor: _animation,
                  child: Padding(
                    padding:
                        const EdgeInsets.only(left: 34, right: 8, bottom: 8),
                    child: Column(
                      children: [
                        _BranchContactRow(
                          continueBelow: true,
                          icon: Icons.confirmation_number_outlined,
                          title: widget.l10n.contactWithTicket,
                          subtitle: l10n.getPrioritySupportWithTicketTracking,
                          badge: widget.l10n.recommend,
                          onTap: () =>
                              Get.to(() => const SupportTicketScreen()),
                        ),
                        Divider(
                            height: 1,
                            indent: 10,
                            endIndent: 16,
                            color: context.appColors.separator),
                        _BranchContactRow(
                          continueBelow: false,
                          icon: Icons.mail_outline_rounded,
                          title: l10n.contactWithoutSupportTicket,
                          subtitle: l10n.directContactViaEmailChatOrPhone,
                          onTap: () =>
                              Get.to(() => const DirectContactScreen()),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SettingsTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const SettingsTile(
      {super.key,
      required this.title,
      required this.icon,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _RoundIcon(icon: icon),
      title: Text(title,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: context.appColors.textPrimary,
          )),
      trailing: Icon(Icons.chevron_right_rounded,
          color: context.appColors.textTertiary),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ModernColors.surfaceIconCircle,
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}

class _BranchContactRow extends StatelessWidget {
  const _BranchContactRow({
    required this.continueBelow,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  final bool continueBelow;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 28,
            child: CustomPaint(
              painter: _BranchPainter(
                color: colors.cyan,
                continueBelow: continueBelow,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 10, 0, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(icon, color: colors.cyan, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          color: colors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: colors.success),
                          ),
                          child: Text(
                            badge!,
                            style: GoogleFonts.poppins(
                              color: colors.success,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          color: colors.textSecondary,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: colors.textTertiary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BranchPainter extends CustomPainter {
  const _BranchPainter({required this.color, required this.continueBelow});

  final Color color;
  final bool continueBelow;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const x = 8.0;
    final midY = size.height / 2;
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, continueBelow ? size.height : midY),
      paint,
    );
    canvas.drawLine(Offset(x, midY), Offset(size.width, midY), paint);
  }

  @override
  bool shouldRepaint(covariant _BranchPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.continueBelow != continueBelow;
}
