import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/data/models/api_models.dart';
import 'package:x3vpn/pages/profile/components/subscription_members_dialog.dart';
import 'package:x3vpn/pages/profile/profile_logic.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';
import 'package:x3vpn/widgets/custom_button.dart';

import '../../../core/theme/modern_colors.dart';

class SubscriptionCard extends StatefulWidget {
  final AppLocalizations l10n;
  final SubscriptionData? subscription;
  final List<SubscriptionDevice> deviceData;
  final bool showSwitchPlan;
  final VoidCallback? onSwitchPlan;
  final bool isGuest;

  const SubscriptionCard({
    super.key,
    required this.l10n,
    this.subscription,
    this.deviceData = const [],
    this.showSwitchPlan = false,
    this.onSwitchPlan,
    this.isGuest = false,
  });

  @override
  State<SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends State<SubscriptionCard>
    with TickerProviderStateMixin {
  // Animation controller for device management expansion
  late AnimationController _animationController;
  late Animation<double> _animation;

  // Device management state
  bool _isDeviceSectionExpanded = false;
  bool _isRemoving = false;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  void _toggleDeviceSection() {
    setState(() {
      _isDeviceSectionExpanded = !_isDeviceSectionExpanded;
      if (_isDeviceSectionExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      color: context.appColors.card,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: context.appColors.separator),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.l10n.planInfo,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: context.appColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      // Switch Plan Button in header
                      if (widget.showSwitchPlan)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: widget.onSwitchPlan,
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: context.appColors.cyan
                                      .withValues(alpha: .7),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.swap_horiz_rounded,
                                    color: context.appColors.cyan,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    widget.l10n.switchSubscription,
                                    style: GoogleFonts.poppins(
                                      color: context.appColors.textPrimary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (widget.subscription != null &&
                      (widget.subscription!.canManageMembers ||
                          widget.subscription!.isSharedPlan)) ...[
                    const SizedBox(height: 12),
                    PlanSharingActions(subscription: widget.subscription!),
                  ],
                  const SizedBox(height: 14),
                  Divider(color: context.appColors.separator, height: 1),
                  const SizedBox(height: 14),
                  _buildDetailRow(
                      widget.l10n.planType,
                      widget.subscription?.planName ?? widget.l10n.freePlan,
                      CupertinoIcons.star_fill),
                  const SizedBox(height: 12),
                  Divider(color: context.appColors.separator, height: 1),
                  const SizedBox(height: 14),
                  _buildDetailRow(widget.l10n.validUntil,
                      _getValidUntilDisplay(), CupertinoIcons.calendar),
                  if (!widget.isGuest) ...[
                    const SizedBox(height: 12),
                    Divider(color: context.appColors.separator, height: 1),
                    _buildDeviceRow(),
                  ],
                ],
              ),
            ),
            SizeTransition(
              sizeFactor: _animation,
              child: Column(
                children: [
                  _buildDeviceManagementContent(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: context.appColors.cyan, size: 20),
        const SizedBox(width: 12),
        Text(title,
            style: GoogleFonts.poppins(
                color: context.appColors.textSecondary, fontSize: 16)),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: context.appColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  String _getValidUntilDisplay() {
    if (widget.subscription == null) return widget.l10n.unknown;

    if (widget.subscription!.isFreeplan) {
      return widget.l10n.neverExpires;
    }

    try {
      final expiredAt = widget.subscription!.expiredAt;
      if (expiredAt.isEmpty || expiredAt == '0') return widget.l10n.unknown;

      final timestamp = int.parse(expiredAt);
      final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);

      final locale = Localizations.localeOf(context).toLanguageTag();
      return DateFormat.yMMMd(locale).format(date);
    } catch (_) {
      return widget.l10n.unknown;
    }
  }

  /// Get the device usage display text
  String _getDeviceUsageDisplay() {
    if (widget.subscription == null) return '0/1 ${widget.l10n.usedSuffix}';

    final currentDevices = widget.deviceData.length;
    final maxDevices = widget.subscription!.maxDevice;

    return '$currentDevices/$maxDevices ${widget.l10n.usedSuffix}';
  }

  Widget _buildDeviceRow() {
    final usageColor = ModernColors.surfaceBadgeEnd;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _toggleDeviceSection,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(CupertinoIcons.device_laptop,
                  color: context.appColors.cyan, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.l10n.devices,
                      style: GoogleFonts.poppins(
                        color: context.appColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _isDeviceSectionExpanded
                          ? widget.l10n.tapToCollapse
                          : widget.l10n.tapToManageDevices,
                      style: GoogleFonts.poppins(
                        color: context.appColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                _getDeviceUsageDisplay(),
                style: GoogleFonts.poppins(
                  color: usageColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 4),
              RotationTransition(
                turns: Tween(begin: 0.0, end: 0.5).animate(_animation),
                child: Icon(
                  Icons.expand_more_rounded,
                  color: context.appColors.textSecondary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceManagementContent() {
    if (widget.deviceData.isEmpty) {
      return _buildEmptyDeviceState(Theme.of(context));
    } else {
      return _buildDeviceList(Theme.of(context));
    }
  }

  Widget _buildEmptyDeviceState(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.appColors.textSecondary.withOpacity(0.24),
          width: 1,
        ),
        color: context.appColors.cardLight.withOpacity(0.28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.appColors.primary.withOpacity(0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(
              CupertinoIcons.device_laptop,
              color: context.appColors.cyan,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.l10n.noDevicesFound,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: context.appColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          // Only show Add Device button if not at max capacity
          if (!_isAtMaxDeviceCapacity())
            CustomButton(
              text: widget.l10n.addThisDevice,
              fullWidth: true,
              height: 48,
              onPressed: _registerDevice,
              icon: const Icon(CupertinoIcons.add, size: 18),
              foregroundColor: context.appColors.textPrimary,
              backgroundColor: context.appColors.primary,
              borderRadius: BorderRadius.circular(10),
            )
          else
            // Show max capacity info when at limit in empty state
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: context.appColors.warning.withOpacity(0.14),
                border: Border.all(
                  color: context.appColors.warning.withOpacity(0.55),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: context.appColors.warning,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.l10n.maximumDeviceLimitReached,
                      style: GoogleFonts.poppins(
                        color: context.appColors.textPrimary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDeviceList(ThemeData theme) {
    return Column(
      children: [
        ...widget.deviceData.asMap().entries.map((entry) {
          final index = entry.key;
          final device = entry.value;
          return Padding(
            padding:
                EdgeInsets.only(top: index == 0 ? 4 : 10, left: 16, right: 16),
            child: _buildDeviceItem(theme, device, device.isCurrentDevice),
          );
        }),
        if (!_isAtMaxDeviceCapacity())
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 12),
            child: CustomButton(
              text: widget.l10n.addThisDevice,
              fullWidth: true,
              height: 48,
              variant: CustomButtonVariant.outline,
              onPressed: _registerDevice,
              icon: const Icon(CupertinoIcons.add, size: 18),
              foregroundColor: theme.colorScheme.primary,
              borderColor: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        if (_isAtMaxDeviceCapacity()) ...[
          const SizedBox(height: 14),
          Divider(color: ModernColors.surfaceBadgeEnd, height: 1, thickness: 1),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline,
                    color: ModernColors.surfaceBadgeEnd, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.l10n.deviceLimitReachedRemove,
                    style: GoogleFonts.poppins(
                      color: context.appColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDeviceItem(
      ThemeData theme, SubscriptionDevice device, bool isCurrentDevice) {
    if (isCurrentDevice) {
      return _buildCurrentDeviceContent(theme, device);
    } else {
      return Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: context.appColors.cardLight.withOpacity(0.42),
          border: Border.all(
              color: context.appColors.textSecondary.withOpacity(.14)),
        ),
        child: _buildRegularDeviceContent(theme, device),
      );
    }
  }

  Widget _buildCurrentDeviceContent(
      ThemeData theme, SubscriptionDevice device) {
    final displayName =
        device.name.trim().isEmpty ? device.deviceDisplayName : device.name;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ModernColors.accentSecondary),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF2C5BB8),
            Color(0xFF2C5BB8),
            Color(0xFF2C5BB8),
          ],
          stops: [0, .55, 1],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .1),
                  border: Border.all(
                    color: ModernColors.accentSecondary,
                  ),
                ),
                child: const Icon(Icons.star_outline_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.cyan,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.l10n.currentDeviceBadge.toUpperCase(),
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: .6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: -.4,
                      ),
                    ),
                  ],
                ),
              ),
              _isRemoving
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () =>
                            _showRemoveConfirmation(context, device, true),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: .2),
                            ),
                            color: Colors.white.withValues(alpha: .1),
                          ),
                          child: const Icon(Icons.delete_outline,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: ModernColors.surfacePremium,
              border: Border.all(
                color: ModernColors.teal400,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: ModernColors.teal400,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  widget.l10n.activeStatus,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: ModernColors.teal400,
                    letterSpacing: .4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Thiết kế cho Regular Device
  Widget _buildRegularDeviceContent(
      ThemeData theme, SubscriptionDevice device) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: context.appColors.primary.withOpacity(0.16),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            CupertinoIcons.device_laptop,
            color: context.appColors.cyan,
            size: 16,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                device.deviceDisplayName,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: context.appColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                device.name,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'monospace',
                  color: context.appColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _isRemoving
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.onPrimary.withOpacity(0.7),
                ),
              )
            : Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showRemoveConfirmation(context, device, false),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    child: Icon(Icons.delete_outline,
                        color: theme.colorScheme.onPrimary.withOpacity(0.6),
                        size: 18),
                  ),
                ),
              ),
      ],
    );
  }

  /// Check if at maximum device capacity
  bool _isAtMaxDeviceCapacity() {
    if (widget.subscription == null) return false;

    final currentDevices = widget.deviceData.length;
    final maxDevices = widget.subscription!.maxDevice;

    return currentDevices >= maxDevices;
  }

  Future<void> _registerDevice() async {
    try {
      final subscriptionId = widget.subscription?.idSubscription;
      if (subscriptionId == null) return;
      final success =
          await Get.find<ProfileLogic>().registerDevice(subscriptionId);
      if (!mounted) return;
      CustomSnackBar.show(
        context,
        message: success
            ? widget.l10n.deviceRegisteredSuccess
            : widget.l10n.deviceRegisteredFailed,
        type: success ? CustomSnackBarType.success : CustomSnackBarType.error,
      );
    } catch (e) {
      debugPrint('Error registering device: $e');
      if (mounted) {
        CustomSnackBar.error(
          context,
          '${widget.l10n.errorRegisteringDevice}: ${e.toString()}',
        );
      }
    }
  }

  Future<void> _removeDevice(
      SubscriptionDevice device, bool isCurrentDevice) async {
    setState(() {
      _isRemoving = true;
    });

    try {
      await Get.find<ProfileLogic>().removeDevice(device);

      // If removing current device, show appropriate message
      if (isCurrentDevice) {
        CustomSnackBar.warning(
          context,
          widget.l10n.currentDeviceRemovedLoginAgain,
        );
      }

      // The controller has already refreshed its device data.
      if (mounted) {
        CustomSnackBar.success(context, widget.l10n.deviceRemovedSuccess);
      }

      if (mounted) setState(() => _isRemoving = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRemoving = false);

      CustomSnackBar.error(
        context,
        '${widget.l10n.deviceRemoveFailed}: ${e.toString()}',
      );
    }
  }

  void _showRemoveConfirmation(
      BuildContext context, SubscriptionDevice device, bool isCurrentDevice) {
    CustomDialog.show<void>(
      context: context,
      barrierDismissible: true,
      icon: Icons.delete_outline_rounded,
      type: CustomDialogType.error,
      title: widget.l10n.removeDeviceTitle,
      message: isCurrentDevice
          ? widget.l10n.confirmRemoveCurrentDevice
          : widget.l10n.confirmRemoveDevice,
      secondaryText: widget.l10n.cancel,
      primaryText: widget.l10n.remove,
      onPrimary: (dialogContext) {
        Navigator.of(dialogContext).pop();
        _removeDevice(device, isCurrentDevice);
      },
    );
  }
}
