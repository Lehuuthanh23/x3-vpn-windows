import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/data/models/api_models.dart';
import 'package:x3vpn/pages/profile/components/logout_button.dart';
import 'package:x3vpn/pages/profile/components/settings_section.dart';
import 'package:x3vpn/pages/profile/components/subscription_card.dart';
import 'package:x3vpn/pages/profile/components/subscription_members_dialog.dart';
import 'package:x3vpn/pages/profile/profile_logic.dart';
import 'package:x3vpn/pages/vpn/vpn_logic.dart';
import 'package:x3vpn/routes/app_navigator.dart';
import 'package:x3vpn/routes/app_routes.dart';
import 'package:x3vpn/widgets/language_selector_button.dart';
import 'package:x3vpn/widgets/shared/loading_dialog.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';
import 'package:x3vpn/widgets/custom_button.dart';
import 'package:x3vpn/widgets/base_page.dart';

import '../../core/theme/modern_colors.dart';

Color adaptiveCardColor(BuildContext context) {
  final theme = Theme.of(context);
  return theme.brightness == Brightness.dark
      ? ModernColors.surfacePremium
      : theme.cardColor;
}

class AccountInfoScreen extends GetView<ProfileLogic> {
  const AccountInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GetBuilder<ProfileLogic>(
      autoRemove: false, // The route binding owns the controller, not this tab.
      builder: (logic) => BasePage(
        backgroundColor: context.appColors.pageBottom,
        title: l10n.navProfile,
        centerTitle: false,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: LanguageSelectorButton(),
          ),
        ],
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: context.appColors.pageGradient,
          ),
          child: Stack(
            children: [
              RefreshIndicator(
                onRefresh: logic.reloadAccount,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (logic.isLoading || !logic.isUserStateResolved)
                      const _AccountInfoShimmer()
                    else if (logic.isGuestUser)
                      _FreeAccountCard(
                        l10n: l10n,
                        isGuest: logic.isGuestUser,
                        email: logic.userEmail,
                      )
                    else ...[
                      _PremiumIdentityHeader(
                          email: logic.userEmail,
                          isGuest: logic.isGuestUser,
                          isFreeplan:
                              logic.displayedSubscription?.isFreeplan ?? false),
                      const SizedBox(height: 22),
                      if (logic.subscriptionError != null)
                        _SectionError(
                          error: logic.subscriptionError!,
                          onRetry: logic.retrySubscriptionData,
                        )
                      else
                        SubscriptionCard(
                          l10n: l10n,
                          subscription: logic.displayedSubscription,
                          deviceData: logic.deviceData,
                          showSwitchPlan: logic.allSubscriptions.length >= 2,
                          onSwitchPlan: () => _showSubscriptionChooser(
                            context,
                            logic,
                            l10n,
                          ),
                          isGuest: false,
                        ),
                    ],
                    const SizedBox(height: 24),
                    SettingsSection(
                      l10n: l10n,
                      showSubscriptionSwitcher: false,
                    ),
                    if (!logic.isLoading &&
                        logic.isUserStateResolved &&
                        !logic.isGuestUser) ...[
                      const SizedBox(height: 24),
                      LogoutButton(l10n: l10n, buildContext: context),
                      const SizedBox(height: 16),
                      _DeleteAccountButton(
                        label: l10n.deleteAccount,
                        onPressed: () => _confirmDeleteAccount(
                          context,
                          logic,
                          l10n,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSubscriptionChooser(
    BuildContext context,
    ProfileLogic logic,
    AppLocalizations l10n,
  ) async {
    final selectedId = await CustomDialog.show<String>(
      context: context,
      title: l10n.selectSubscription,
      icon: Icons.workspace_premium_outlined,
      secondaryText: l10n.cancel,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.selectSubscription,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 420),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.only(top: 14),
              itemCount: logic.allSubscriptions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final subscription = logic.allSubscriptions[index];
                final selected = subscription.idSubscription ==
                    logic.displayedSubscription?.idSubscription;
                return _buildSubscriptionChoiceTile(
                  context,
                  logic,
                  subscription,
                  selected,
                  l10n,
                );
              },
            ),
          ),
        ],
      ),
    );

    if (selectedId == null ||
        selectedId == logic.displayedSubscription?.idSubscription ||
        !context.mounted) {
      return;
    }

    final vpn = Get.isRegistered<VpnLogic>() ? Get.find<VpnLogic>() : null;
    final mustDisconnect = vpn != null && !vpn.status.isDisconnected;
    if (mustDisconnect) {
      final confirmed = await CustomDialog.show<bool>(
        context: context,
        title: l10n.switchSubscriptionDisconnectTitle,
        message: l10n.switchSubscriptionDisconnectMessage,
        icon: Icons.vpn_lock_outlined,
        type: CustomDialogType.warning,
        primaryText: l10n.switchSubscriptionDisconnectConfirm,
        primaryResult: true,
        secondaryText: l10n.cancel,
        secondaryResult: false,
      );
      if (confirmed != true || !context.mounted) return;
    }

    LoadingDialog.show(context);
    var success = false;
    try {
      if (vpn != null && mustDisconnect) {
        await vpn.disconnect();
        if (!vpn.status.isDisconnected) {
          if (context.mounted) {
            CustomSnackBar.show(
              context,
              message: l10n.vpnDisconnectFailed,
              type: CustomSnackBarType.error,
            );
          }
          return;
        }
      }
      if (!context.mounted) return;
      success = await logic.changeSubscription(context, selectedId);
    } finally {
      if (context.mounted) LoadingDialog.hide(context);
    }
    if (!context.mounted) return;
    CustomSnackBar.show(
      context,
      message:
          success ? l10n.subscriptionSwitched : l10n.subscriptionSwitchError,
      type: success ? CustomSnackBarType.success : CustomSnackBarType.error,
    );
  }

  Widget _buildSubscriptionChoiceTile(
    BuildContext context,
    ProfileLogic logic,
    SubscriptionData subscription,
    bool selected,
    AppLocalizations l10n,
  ) {
    final accent = subscription.isFreeplan
        ? context.appColors.cyan
        : context.appColors.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: selected
              ? [accent.withValues(alpha: .18), context.appColors.cardLight]
              : [
                  context.appColors.cardLight.withValues(alpha: .72),
                  context.appColors.card
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? accent : context.appColors.separator,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: .14),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () =>
                  Navigator.of(context).pop(subscription.idSubscription),
              borderRadius: BorderRadius.circular(18),
              splashColor: accent.withValues(alpha: .10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        subscription.isFreeplan
                            ? Icons.shield_outlined
                            : Icons.workspace_premium_outlined,
                        color: accent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subscription.name.isNotEmpty
                                ? subscription.name
                                : (subscription.isFreeplan
                                    ? l10n.freePlan
                                    : l10n.premiumLabel),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.appColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (subscription.isSharedPlan ||
                              subscription.canManageMembers) ...[
                            const SizedBox(height: 6),
                            SubscriptionRoleBadge(subscription: subscription),
                          ],
                          const SizedBox(height: 5),
                          Text(
                            '${subscription.currentDevice}/${subscription.maxDevice} ${l10n.usedSuffix} • ${l10n.expiredAt}: ${_formatSubscriptionDate(context, subscription)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.appColors.textSecondary,
                              fontSize: 11,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: selected
                          ? Icon(Icons.check_circle_rounded,
                              key: const ValueKey('selected'),
                              color: accent,
                              size: 23)
                          : Icon(Icons.radio_button_unchecked_rounded,
                              key: const ValueKey('unselected'),
                              color: context.appColors.textTertiary,
                              size: 23),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (subscription.canManageMembers || subscription.isSharedPlan)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (subscription.canManageMembers)
                    PlanActionChip(
                      label: l10n.manageMembers,
                      icon: Icons.group_outlined,
                      color: context.appColors.cyan,
                      onTap: () => SubscriptionMembersDialog.show(
                        context,
                        subscription,
                      ),
                    ),
                  if (subscription.isSharedPlan)
                    PlanActionChip(
                      label: l10n.leaveSubscription,
                      icon: Icons.logout_rounded,
                      color: context.appColors.error,
                      onTap: () async {
                        final left = await confirmLeaveSharedSubscription(
                          context,
                          logic,
                          subscription,
                        );
                        if (left && context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _formatSubscriptionDate(
    BuildContext context,
    SubscriptionData subscription,
  ) {
    final l10n = AppLocalizations.of(context);
    if (subscription.isFreeplan) return l10n.neverExpires;
    final timestamp = int.tryParse(subscription.expiredAt);
    if (timestamp == null || timestamp == 0) return l10n.unknown;
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    ProfileLogic logic,
    AppLocalizations l10n,
  ) async {
    final confirmed = await CustomDialog.show<bool>(
      context: context,
      title: l10n.deleteAccount,
      message: l10n.deleteAccountConfirmation,
      icon: Icons.delete_forever_outlined,
      type: CustomDialogType.error,
      secondaryText: l10n.cancel,
      primaryText: l10n.confirmDelete,
      primaryResult: true,
    );

    if (confirmed != true || !context.mounted) return;

    LoadingDialog.show(context, message: l10n.deletingAccount);
    try {
      await logic.deleteAccount();
      if (context.mounted) {
        LoadingDialog.hide(context);
        AppNavigator.to<void>(AppRoutes.loginScreen);
      }
    } catch (_) {
      if (!context.mounted) return;
      LoadingDialog.hide(context);
      CustomSnackBar.error(context, l10n.accountDeleteFailed);
    }
  }
}

class _AccountInfoShimmer extends StatefulWidget {
  const _AccountInfoShimmer();

  @override
  State<_AccountInfoShimmer> createState() => _AccountInfoShimmerState();
}

class _AccountInfoShimmerState extends State<_AccountInfoShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Column(
        children: [
          _ShimmerMask(
            animationValue: _controller.value,
            child: const Column(
              children: [
                _ShimmerBlock(width: 84, height: 84, isCircle: true),
                SizedBox(height: 12),
                _ShimmerBlock(width: 148, height: 22, radius: 8),
                SizedBox(height: 8),
                _ShimmerBlock(width: 96, height: 26, radius: 20),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _ShimmerCard(
            animationValue: _controller.value,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _ShimmerBlock(width: 120, height: 18),
                    Spacer(),
                    _ShimmerBlock(width: 118, height: 32, radius: 24),
                  ],
                ),
                SizedBox(height: 16),
                _ShimmerPlanRow(),
                SizedBox(height: 16),
                _ShimmerPlanRow(labelWidth: 96, valueWidth: 88),
                SizedBox(height: 16),
                _ShimmerPlanRow(labelWidth: 132, valueWidth: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerMask extends StatelessWidget {
  const _ShimmerMask({required this.animationValue, required this.child});

  final double animationValue;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final position = -1.5 + animationValue * 3;
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment(position - 1, 0),
        end: Alignment(position + 1, 0),
        colors: [
          colors.shimmerBase,
          colors.shimmerHighlight,
          colors.shimmerBase,
        ],
        stops: const [.2, .5, .8],
      ).createShader(bounds),
      child: child,
    );
  }
}

class _ShimmerPlanRow extends StatelessWidget {
  const _ShimmerPlanRow({this.labelWidth = 108, this.valueWidth = 72});

  final double labelWidth;
  final double valueWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const _ShimmerBlock(width: 20, height: 20, isCircle: true),
        const SizedBox(width: 12),
        _ShimmerBlock(width: labelWidth, height: 14),
        const Spacer(),
        _ShimmerBlock(width: valueWidth, height: 14),
      ],
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard({required this.animationValue, required this.child});

  final double animationValue;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: adaptiveCardColor(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.separator),
      ),
      child: _ShimmerMask(animationValue: animationValue, child: child),
    );
  }
}

class _ShimmerBlock extends StatelessWidget {
  const _ShimmerBlock({
    this.width = double.infinity,
    required this.height,
    this.isCircle = false,
    this.radius = 8,
  });

  final double width;
  final double height;
  final bool isCircle;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

class _SectionError extends StatelessWidget {
  const _SectionError({required this.error, required this.onRetry});

  final String error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => Card(
        color: context.appColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.error_outline,
                  color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 12),
              Text(error, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              CustomButton(
                text: AppLocalizations.of(context).retry,
                fullWidth: false,
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
      );
}

class _DeleteAccountButton extends StatelessWidget {
  const _DeleteAccountButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CustomButton(
        text: label,
        fullWidth: true,
        height: 52,
        variant: CustomButtonVariant.outline,
        color: CustomButtonColor.danger,
        onPressed: onPressed,
        icon: const Icon(Icons.delete_forever),
        foregroundColor: context.appColors.error,
        borderColor: context.appColors.error.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(24),
      );
}

class _PremiumIdentityHeader extends StatelessWidget {
  const _PremiumIdentityHeader(
      {required this.email, required this.isGuest, required this.isFreeplan});

  final String? email;
  final bool isGuest;
  final bool isFreeplan;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final name = _displayName(email);
    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ModernColors.surfaceBadgeEnd, Color(0xFFF08A4B)],
            ),
            boxShadow: [
              BoxShadow(
                color: ModernColors.surfaceBadgeEnd.withValues(alpha: .35),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          padding: const EdgeInsets.all(3),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary,
            ),
            alignment: Alignment.center,
            child: Text(
              _initials(name),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          style: TextStyle(
            color: colors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                ModernColors.surfaceBadgeStart,
                ModernColors.surfaceBadgeEnd
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isFreeplan)
                const Icon(Icons.workspace_premium_rounded,
                    color: Color(0xFF3A2A00), size: 16),
              const SizedBox(width: 4),
              Text(
                (!isFreeplan)
                    ? AppLocalizations.of(context).premiumLabel
                    : AppLocalizations.of(context).freePlan,
                style: const TextStyle(
                  color: Color(0xFF3A2A00),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _displayName(String? email) {
    final local = (email ?? '').split('@').first.trim();
    if (local.isEmpty) return 'X3';
    return local
        .split(RegExp(r'[._\-+]'))
        .where((part) => part.isNotEmpty)
        .map((part) =>
            '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
        .join(' ');
  }

  String _initials(String name) {
    final parts = name.split(' ').where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return 'X3';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _FreeAccountCard extends StatelessWidget {
  const _FreeAccountCard({
    required this.l10n,
    required this.isGuest,
    required this.email,
  });

  final AppLocalizations l10n;
  final bool isGuest;
  final String? email;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: context.appColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .16),
                ),
                child: const Icon(Icons.person_outline_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isGuest ? l10n.guestAccount : (email ?? l10n.account),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            ModernColors.surfaceBadgeStart,
                            ModernColors.surfaceBadgeEnd
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l10n.freePlan,
                        style: const TextStyle(
                          color: Color(0xFF3A2A00),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.white.withValues(alpha: .22)),
          const SizedBox(height: 12),
          Text(
            l10n.guestUserBannerTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: l10n.guestUserBannerButton,
            fullWidth: true,
            height: 48,
            backgroundColor: context.appColors.cyan,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.login_outlined, size: 18),
            borderRadius: BorderRadius.circular(28),
            onPressed: () => AppNavigator.to<void>(
              isGuest ? AppRoutes.loginScreen : AppRoutes.packagesScreen,
              arguments: isGuest ? {'isGuest': true} : {'showLeading': true},
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              l10n.guestUserBannerMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: .9),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
