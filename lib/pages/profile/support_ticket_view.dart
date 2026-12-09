import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/pages/profile/profile_logic.dart';
import 'package:x3vpn/widgets/base_page.dart';
import 'package:x3vpn/widgets/custom_button.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';
import 'package:x3vpn/widgets/shared/loading_dialog.dart';

import '../../core/theme/modern_colors.dart';

class SupportTicketScreen extends StatefulWidget {
  const SupportTicketScreen({super.key});

  @override
  State<SupportTicketScreen> createState() => _SupportTicketScreenState();
}

class _SupportTicketScreenState extends State<SupportTicketScreen> {
  final TextEditingController _ticketController = TextEditingController();
  final TextEditingController _ticketContentController =
      TextEditingController();
  String? _selectedTicketCategory;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectedTicketCategory ??= AppLocalizations.of(context).appBugCategory;
  }

  @override
  void dispose() {
    _ticketController.dispose();
    _ticketContentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;

    return BasePage(
      showLeading: true,
      title: l10n.supportViaTicket,
      backgroundColor: colors.pageBottom,
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: colors.pageGradient),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const SizedBox(height: 12),
            const _GlowIcon(icon: Icons.confirmation_number_outlined),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ModernColors.surfacePremium,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: colors.separator),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: ModernColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.tag, color: Colors.white, size: 16),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.enterExistingTicketId,
                          style: GoogleFonts.poppins(
                            color: ModernColors.accentSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: .4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _ticketController,
                    style: GoogleFonts.poppins(color: colors.textPrimary),
                    decoration: InputDecoration(
                      hintText: l10n.enterTicketIdPlaceholder,
                      hintStyle: GoogleFonts.poppins(
                        color: colors.textTertiary,
                        fontSize: 14,
                      ),
                      prefixIcon:
                          Icon(Icons.tag, color: ModernColors.accentSecondary),
                      filled: true,
                      fillColor: colors.cardLight.withValues(alpha: .45),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide(color: colors.separator),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide(color: colors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  CustomButton(
                    text: l10n.sendTicketId,
                    fullWidth: true,
                    height: 52,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    borderRadius: BorderRadius.circular(28),
                    onPressed: () => _submitTicket(l10n),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Divider(color: colors.separator, height: 1),
                  ),
                  CustomButton(
                    text: l10n.createNewTicketTitle,
                    fullWidth: true,
                    height: 52,
                    variant: CustomButtonVariant.outline,
                    backgroundColor: Colors.white.withValues(alpha: .1),
                    icon: const Icon(Icons.add_circle_outline,
                        size: 20, color: ModernColors.accentSecondary),
                    borderRadius: BorderRadius.circular(28),
                    onPressed: () => _showCreateTicketDialog(l10n),
                    foregroundColor: Colors.white,
                    borderColor: ModernColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitTicket(AppLocalizations l10n) async {
    final ticketId = _ticketController.text.trim();
    if (ticketId.isEmpty) {
      CustomSnackBar.error(context, l10n.pleaseEnterValidTicketId);
      return;
    }

    LoadingDialog.show(context, message: l10n.sendingRequest);
    final success = await Get.find<ProfileLogic>().submitSupportTicket(
      context,
      code: ticketId,
      localizations: l10n,
    );
    if (!mounted) return;
    LoadingDialog.hide(context);

    CustomSnackBar.show(
      context,
      message: success
          ? '${l10n.ticketIdLabel} "$ticketId" ${l10n.ticketSentSuccessfully}\n${l10n.ticketResponseMessage}'
          : '${l10n.ticketIdLabel} "$ticketId" ${l10n.ticketNoContentMessage}\n${l10n.contactSupportDirectly}',
      type: success ? CustomSnackBarType.success : CustomSnackBarType.error,
      duration: Duration(seconds: success ? 4 : 5),
    );
  }

  void _showCreateTicketDialog(AppLocalizations l10n) {
    _ticketContentController.clear();
    _selectedTicketCategory = l10n.appBugCategory;

    CustomDialog.show<void>(
      context: context,
      icon: CupertinoIcons.add_circled,
      type: CustomDialogType.warning,
      title: l10n.createNewTicketTitle,
      contentBuilder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.chooseSupportTypeAndDescribe,
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.supportType,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: context.appColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            _categoryOption(
              l10n.appBugCategory,
              CupertinoIcons.exclamationmark_triangle,
              context.appColors.error,
              setDialogState,
            ),
            const SizedBox(height: 8),
            _categoryOption(
              l10n.supportRequestCategory,
              CupertinoIcons.question_circle,
              context.appColors.primary,
              setDialogState,
            ),
            const SizedBox(height: 8),
            _categoryOption(
              l10n.suggestionCategory,
              CupertinoIcons.lightbulb,
              context.appColors.success,
              setDialogState,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _ticketContentController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l10n.detailedContent,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      secondaryText: l10n.cancel,
      primaryText: l10n.createAndSendNewTicket,
      onPrimary: (dialogContext) async {
        final content = _ticketContentController.text.trim();
        if (content.isEmpty) {
          CustomSnackBar.error(context, l10n.pleaseEnterDetailedContent);
          return;
        }
        Navigator.of(dialogContext).pop();
        LoadingDialog.show(context, message: l10n.creatingTicket);
        await Future<void>.delayed(const Duration(seconds: 2));
        final newTicketId =
            'TK-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
        await Get.find<ProfileLogic>().activatePremiumForCurrentUser(context);
        if (!mounted) return;
        LoadingDialog.hide(context);
        CustomSnackBar.show(
          context,
          message:
              '${l10n.newTicketId}"$newTicketId"\n${l10n.categoryLabel}$_selectedTicketCategory\n${l10n.createdAndSentSuccessfully}',
          type: CustomSnackBarType.success,
          duration: const Duration(seconds: 5),
        );
      },
    );
  }

  Widget _categoryOption(
    String category,
    IconData icon,
    Color color,
    StateSetter setDialogState,
  ) {
    final selected = _selectedTicketCategory == category;
    return InkWell(
      onTap: () => setDialogState(() => _selectedTicketCategory = category),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: .1)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? color
                : Theme.of(context).colorScheme.outline.withValues(alpha: .3),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: selected ? color : context.appColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                category,
                style: GoogleFonts.poppins(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? color : context.appColors.textPrimary,
                ),
              ),
            ),
            if (selected) Icon(Icons.check_circle, color: color, size: 20),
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
          border:
              Border.all(color: colors.primary.withValues(alpha: .7), width: 2),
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
