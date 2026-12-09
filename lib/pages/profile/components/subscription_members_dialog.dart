import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/theme/modern_colors.dart';
import 'package:x3vpn/data/models/api_models.dart';
import 'package:x3vpn/pages/profile/profile_logic.dart';
import 'package:x3vpn/widgets/custom_button.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';

final _memberEmailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class SubscriptionRoleBadge extends StatelessWidget {
  const SubscriptionRoleBadge({super.key, required this.subscription});

  final SubscriptionData subscription;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shared = subscription.isSharedPlan;
    final label = shared ? l10n.sharedSubscription : l10n.ownedSubscription;
    final foreground =
        shared ? ModernColors.textOnBadge : context.appColors.cyan;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: shared
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF7D477), Color(0xFFF5C04A)],
              )
            : null,
        color: shared ? null : context.appColors.cyan.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class PlanActionChip extends StatelessWidget {
  const PlanActionChip({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withValues(alpha: .7)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: colors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PlanSharingActions extends StatelessWidget {
  const PlanSharingActions({super.key, required this.subscription});

  final SubscriptionData subscription;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SubscriptionRoleBadge(subscription: subscription),
        if (subscription.canManageMembers || subscription.isSharedPlan) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (subscription.canManageMembers)
                PlanActionChip(
                  label: l10n.manageMembers,
                  icon: Icons.group_outlined,
                  color: context.appColors.cyan,
                  onTap: () =>
                      SubscriptionMembersDialog.show(context, subscription),
                ),
              if (subscription.isSharedPlan)
                PlanActionChip(
                  label: l10n.leaveSubscription,
                  icon: Icons.logout_rounded,
                  color: context.appColors.error,
                  onTap: () => confirmLeaveSharedSubscription(
                    context,
                    Get.find<ProfileLogic>(),
                    subscription,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class SubscriptionMembersDialog extends StatefulWidget {
  const SubscriptionMembersDialog({super.key, required this.subscription});

  final SubscriptionData subscription;

  static Future<void> show(
    BuildContext context,
    SubscriptionData subscription,
  ) {
    final l10n = AppLocalizations.of(context);
    return CustomDialog.show<void>(
      context: context,
      title: l10n.manageMembers,
      icon: Icons.group_outlined,
      secondaryText: l10n.cancel,
      contentBuilder: (_) =>
          SubscriptionMembersDialog(subscription: subscription),
    );
  }

  @override
  State<SubscriptionMembersDialog> createState() =>
      _SubscriptionMembersDialogState();
}

class _SubscriptionMembersDialogState extends State<SubscriptionMembersDialog> {
  final _emailController = TextEditingController();
  final _logic = Get.find<ProfileLogic>();

  List<SubscriptionMember> _members = const [];
  int _maxMember = 0;
  bool _loading = true;
  bool _submitting = false;
  String? _removingUserId;
  String? _loadError;
  String? _emailError;

  @override
  void initState() {
    super.initState();
    _maxMember = widget.subscription.maxMember;
    _loadMembers();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  bool get _atCapacity => _maxMember > 0 && _members.length >= _maxMember;

  Future<void> _loadMembers() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final response = await _logic.fetchSubscriptionMembers(
        widget.subscription.idSubscription,
      );
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (!response.isSuccess) {
        setState(() {
          _loading = false;
          _loadError = l10n.subscriptionMemberError(response.errorCode);
        });
        return;
      }
      setState(() {
        _loading = false;
        _members = response.members;
        if (response.maxMember > 0) _maxMember = response.maxMember;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = AppLocalizations.of(context).subscriptionMemberError('');
      });
    }
  }

  Future<void> _addMember() async {
    if (_submitting || _removingUserId != null) return;
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();
    if (!_memberEmailPattern.hasMatch(email)) {
      setState(() => _emailError = l10n.subscriptionMemberError(
            'ERROR_CODE_INVALID_REQUEST',
          ));
      return;
    }
    if (_atCapacity) {
      setState(() => _emailError = l10n.subscriptionMemberError(
            'ERROR_CODE_SUBSCRIPTION_REACHED_MAX_DEVICE',
          ));
      return;
    }

    setState(() {
      _submitting = true;
      _emailError = null;
    });
    try {
      final response = await _logic.addSubscriptionMember(
        subscriptionId: widget.subscription.idSubscription,
        email: email,
      );
      if (!mounted) return;
      if (!response.isSuccess) {
        setState(() {
          _submitting = false;
          _emailError = l10n.subscriptionMemberError(response.errorCode);
        });
        return;
      }
      _emailController.clear();
      setState(() => _submitting = false);
      CustomSnackBar.show(
        context,
        message: l10n.memberAdded,
        type: CustomSnackBarType.success,
      );
      await _loadMembers();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _emailError = l10n.subscriptionMemberError('');
      });
    }
  }

  Future<void> _removeMember(SubscriptionMember member) async {
    if (_submitting || _removingUserId != null) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await CustomDialog.show<bool>(
      context: context,
      title: l10n.remove,
      message: l10n.removeMemberConfirmation(member.email),
      icon: Icons.person_remove_outlined,
      type: CustomDialogType.warning,
      primaryText: l10n.remove,
      primaryResult: true,
      secondaryText: l10n.cancel,
      secondaryResult: false,
    );
    if (confirmed != true || !mounted) return;

    setState(() => _removingUserId = member.idUser);
    try {
      final response = await _logic.removeSubscriptionMember(
        subscriptionId: widget.subscription.idSubscription,
        userId: member.idUser,
      );
      if (!mounted) return;
      if (!response.isSuccess) {
        setState(() => _removingUserId = null);
        CustomSnackBar.show(
          context,
          message: l10n.subscriptionMemberError(response.errorCode),
          type: CustomSnackBarType.error,
        );
        return;
      }
      setState(() => _removingUserId = null);
      CustomSnackBar.show(
        context,
        message: l10n.memberRemoved,
        type: CustomSnackBarType.success,
      );
      await _loadMembers();
    } catch (_) {
      if (!mounted) return;
      setState(() => _removingUserId = null);
      CustomSnackBar.show(
        context,
        message: l10n.subscriptionMemberError(''),
        type: CustomSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.memberCount(_members.length, _maxMember),
          style: TextStyle(color: colors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _emailController,
          enabled: !_submitting && !_atCapacity,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          onSubmitted: (_) => _addMember(),
          style: TextStyle(color: colors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: l10n.memberEmail,
            hintStyle: TextStyle(color: colors.textTertiary, fontSize: 14),
            errorText: _emailError,
            filled: true,
            fillColor: colors.card,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: colors.separator),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: colors.separator),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: colors.primary),
            ),
          ),
        ),
        const SizedBox(height: 10),
        CustomButton(
          text: l10n.addMember,
          onPressed: _submitting || _atCapacity || _loading ? null : _addMember,
          isLoading: _submitting,
          height: 44,
          borderRadius: BorderRadius.circular(14),
          backgroundColor: const Color(0xFFF5C04A),
          foregroundColor: ModernColors.textOnBadge,
        ),
        const SizedBox(height: 14),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          )
        else if (_loadError != null)
          _MemberMessage(
            message: _loadError!,
            actionLabel: l10n.retry,
            onAction: _loadMembers,
          )
        else if (_members.isEmpty)
          _MemberMessage(message: l10n.noMembersYet)
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _members.length,
              padding: EdgeInsets.zero,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, index) {
                final member = _members[index];
                return _MemberTile(
                  member: member,
                  removing: _removingUserId == member.idUser,
                  onRemove: () => _removeMember(member),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.member,
    required this.removing,
    required this.onRemove,
  });

  final SubscriptionMember member;
  final bool removing;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.separator),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.devicesCount(member.deviceCount),
                  style: TextStyle(color: colors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          if (removing)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              onPressed: onRemove,
              icon: Icon(Icons.person_remove_outlined, color: colors.error),
              tooltip: l10n.remove,
            ),
        ],
      ),
    );
  }
}

class _MemberMessage extends StatelessWidget {
  const _MemberMessage({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Text(
            message,
            style: TextStyle(color: colors.textSecondary, fontSize: 13),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

Future<bool> confirmLeaveSharedSubscription(
  BuildContext context,
  ProfileLogic logic,
  SubscriptionData subscription,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await CustomDialog.show<bool>(
    context: context,
    title: l10n.leaveSubscription,
    message: l10n.leaveSubscriptionConfirmation,
    icon: Icons.logout_rounded,
    type: CustomDialogType.warning,
    primaryText: l10n.leaveSubscription,
    primaryResult: true,
    secondaryText: l10n.cancel,
    secondaryResult: false,
  );
  if (confirmed != true || !context.mounted) return false;

  try {
    final response = await logic.leaveSharedSubscription(
      context,
      subscription.idSubscription,
    );
    if (!context.mounted) return response.isSuccess;
    CustomSnackBar.show(
      context,
      message: response.isSuccess
          ? l10n.leftSubscription
          : l10n.subscriptionMemberError(response.errorCode),
      type: response.isSuccess
          ? CustomSnackBarType.success
          : CustomSnackBarType.error,
    );
    return response.isSuccess;
  } catch (_) {
    if (context.mounted) {
      CustomSnackBar.show(
        context,
        message: l10n.subscriptionMemberError(''),
        type: CustomSnackBarType.error,
      );
    }
    return false;
  }
}
