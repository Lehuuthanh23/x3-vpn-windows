import 'dart:async';
import 'package:flutter/material.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/storage/app_shared_preferences.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/pages/vpn/models/vpn_location.dart';
import 'package:x3vpn/routes/app_navigator.dart';
import 'package:x3vpn/widgets/shared/loading_dialog.dart';
import 'package:x3vpn/widgets/shared/custom_snackbar.dart';

class ModernServerPicker extends StatefulWidget {
  final List<VpnLocation> locations;
  final VpnLocation selectedLocation;
  final Future<void> Function() onRandomServerChange;
  final Future<void> Function(VpnLocation location) onServerChange;
  final bool isFreePlan;
  final bool isLoadingLocations;

  const ModernServerPicker({
    super.key,
    required this.locations,
    required this.selectedLocation,
    required this.onRandomServerChange,
    required this.onServerChange,
    this.isFreePlan = false,
    this.isLoadingLocations = false,
  });

  @override
  State<ModernServerPicker> createState() => _ModernServerPickerState();
}

class _ModernServerPickerState extends State<ModernServerPicker> {
  late TextEditingController _searchController;
  late List<VpnLocation> _filteredLocations;
  bool _isLoading = false;
  bool _isOpeningServerSelection = false;

  // Random server change cooldown logic
  static const Duration _cooldownDuration = Duration(minutes: 3);

  DateTime? _lastChangeTime;
  Timer? _cooldownTimer;
  Duration _remainingCooldown = Duration.zero;
  bool _isOnCooldown = false;
  bool _isRandomLoading = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredLocations = List.from(widget.locations);

    // Load cooldown state for free plan users
    if (widget.isFreePlan) {
      _loadLastChangeTime();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ModernServerPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.locations, widget.locations)) {
      _filteredLocations = _filterLocationsForQuery(_searchController.text);
    }
  }

  // Load last change time from SharedPreferences
  Future<void> _loadLastChangeTime() async {
    final lastChangeTimestamp = AppSP.get<int>(AppSPKey.lastFreeServerChange);

    if (lastChangeTimestamp != null) {
      _lastChangeTime =
          DateTime.fromMillisecondsSinceEpoch(lastChangeTimestamp);
      _checkCooldownStatus();
    }
  }

  // Check cooldown status
  void _checkCooldownStatus() {
    if (_lastChangeTime == null) {
      setState(() {
        _isOnCooldown = false;
        _remainingCooldown = Duration.zero;
      });
      return;
    }

    final now = DateTime.now();
    final timeSinceLastChange = now.difference(_lastChangeTime!);

    if (timeSinceLastChange < _cooldownDuration) {
      _remainingCooldown = _cooldownDuration - timeSinceLastChange;
      _isOnCooldown = true;
      _startCooldownTimer();
    } else {
      setState(() {
        _isOnCooldown = false;
        _remainingCooldown = Duration.zero;
      });
    }
  }

  // Start cooldown timer
  void _startCooldownTimer() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final timeSinceLastChange = now.difference(_lastChangeTime!);

      if (timeSinceLastChange >= _cooldownDuration) {
        setState(() {
          _isOnCooldown = false;
          _remainingCooldown = Duration.zero;
        });
        timer.cancel();
      } else {
        setState(() {
          _remainingCooldown = _cooldownDuration - timeSinceLastChange;
        });
      }
    });
  }

  // Handle random server change
  Future<void> _handleRandomServerChange() async {
    if (_isOnCooldown || _isRandomLoading) return;

    setState(() => _isRandomLoading = true);

    try {
      await widget.onRandomServerChange();
      final now = DateTime.now();
      await AppSP.set(
        AppSPKey.lastFreeServerChange,
        now.millisecondsSinceEpoch,
      );
      if (!mounted) return;
      setState(() {
        _lastChangeTime = now;
        _isOnCooldown = true;
        _remainingCooldown = _cooldownDuration;
      });
      _startCooldownTimer();
      CustomSnackBar.success(
        context,
        AppLocalizations.of(context).randomServerChangeSuccess,
      );
    } catch (e) {
      if (mounted) {
        CustomSnackBar.error(
          context,
          '${AppLocalizations.of(context).randomServerChangeError}: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRandomLoading = false);
      }
    }
  }

  // Format cooldown time
  String _formatCooldownTime(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void _filterLocations(String query) {
    setState(() {
      _filteredLocations = _filterLocationsForQuery(query);
    });
  }

  List<VpnLocation> _filterLocationsForQuery(String query) {
    if (query.isEmpty) return List.from(widget.locations);
    final normalizedQuery = query.toLowerCase();
    return widget.locations
        .where(
            (location) => location.name.toLowerCase().contains(normalizedQuery))
        .toList();
  }

  Future<void> _selectServer(VpnLocation location) async {
    if (_isLoading ||
        location.serverId == widget.selectedLocation.serverId ||
        widget.isFreePlan) {
      return;
    }

    setState(() => _isLoading = true);
    var loadingDialogShown = false;

    try {
      // Show loading dialog
      if (mounted) {
        LoadingDialog.show(
          context,
          message: AppLocalizations.of(context).connectingToServer,
        );
        loadingDialogShown = true;
      }

      await widget.onServerChange(location);

      if (mounted) {
        LoadingDialog.hide(context);
        loadingDialogShown = false;
        Navigator.of(context).pop(); // Close server picker
      }
    } catch (e) {
      if (mounted) {
        if (loadingDialogShown) LoadingDialog.hide(context);
        CustomSnackBar.error(
          context,
          '${AppLocalizations.of(context).connectionFailed}: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openServerSelection(VpnLocation location) async {
    if (_isOpeningServerSelection || _isLoading || widget.isFreePlan) return;

    setState(() => _isOpeningServerSelection = true);
    try {
      await AppNavigator.openServerSelection(
        location: location,
        currentSelectedLocation: widget.selectedLocation,
      );
    } finally {
      if (mounted) setState(() => _isOpeningServerSelection = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        gradient: context.appColors.pageGradient,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(),
          if (widget.isFreePlan) _buildFreePlanBanner(),
          _buildSearchBar(),
          if (widget.isLoadingLocations)
            LinearProgressIndicator(
              minHeight: 2,
              color: context.appColors.cyan,
              backgroundColor: context.appColors.cardLight,
            ),
          // Adjust the server list height based on keyboard visibility
          Expanded(
            child: Container(
              // Add bottom padding when keyboard is visible
              padding: EdgeInsets.only(bottom: bottomInset > 0 ? 16 : 0),
              child: _filteredLocations.isEmpty
                  ? widget.isLoadingLocations
                      ? Center(
                          child: CircularProgressIndicator(
                            color: context.appColors.cyan,
                          ),
                        )
                      : _buildEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      itemCount: _filteredLocations.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final location = _filteredLocations[index];
                        // More precise selection logic - avoid duplicate highlights
                        final isSelected = location.serverId ==
                                widget.selectedLocation.serverId &&
                            location.name == widget.selectedLocation.name &&
                            location.flag == widget.selectedLocation.flag;

                        return _buildServerTile(location, isSelected);
                      },
                    ),
            ),
          ),

          // Random Server Button for Free Plan (at bottom)
          if (widget.isFreePlan) _buildRandomServerButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.appColors.separator)),
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 4,
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: context.appColors.textTertiary.withValues(alpha: .45),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).serverPickerTitle,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.3,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: context.appColors.cardLight,
                  foregroundColor: context.appColors.textSecondary,
                ),
                icon: const Icon(Icons.close_rounded, size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFreePlanBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.appColors.warning.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(18),
        border:
            Border.all(color: context.appColors.warning.withValues(alpha: .28)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.appColors.warning.withValues(alpha: .15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.info_outline,
              color: context.appColors.warning,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).freePlanBannerTitle,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).freePlanBannerBody,
                  style: TextStyle(
                    color: context.appColors.textSecondary,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      decoration: BoxDecoration(
        color: context.appColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.appColors.separator),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filterLocations,
        style: TextStyle(
          color: context.appColors.textPrimary,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).searchServersHint,
          hintStyle: TextStyle(
            color: context.appColors.textTertiary,
            fontSize: 16,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: context.appColors.textTertiary,
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _filterLocations('');
                  },
                  icon: Icon(
                    Icons.clear_rounded,
                    color: context.appColors.textTertiary,
                    size: 20,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildServerTile(VpnLocation location, bool isSelected) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? context.appColors.primary.withValues(alpha: .16)
            : context.appColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected
              ? context.appColors.cyan.withValues(alpha: .65)
              : context.appColors.separator,
          width: 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: context.appColors.cyan.withValues(alpha: .08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.isFreePlan || _isLoading || _isOpeningServerSelection
              ? null
              : () {
                  if (location.name == 'Fastest Server') {
                    // Directly select fastest server
                    _selectServer(location);
                  } else {
                    // Navigate to ServerSelectionScreen for location selection
                    _openServerSelection(location);
                  }
                },
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                // Flag
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.appColors.cardLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.appColors.separator),
                  ),
                  child: Center(
                    child: Text(
                      location.flag,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Location info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        location.name == 'Fastest Server'
                            ? AppLocalizations.of(context).fastestServerName
                            : location.name,
                        style: TextStyle(
                          color: widget.isFreePlan
                              ? context.appColors.textTertiary
                              : (isSelected
                                  ? context.appColors.cyan
                                  : context.appColors.textPrimary),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.isFreePlan
                            ? AppLocalizations.of(context)
                                .upgradeRequiredPremium
                            : (location.name == 'Fastest Server'
                                ? '${_getTotalServerCount()} '
                                    '${AppLocalizations.of(context).serversAvailableLabel} '
                                    '${AppLocalizations.of(context).autoSelectSuffix}'
                                : '${location.totalServer ?? 0} '
                                    '${AppLocalizations.of(context).serversAvailableLabel}'),
                        style: TextStyle(
                          color: widget.isFreePlan
                              ? context.appColors.warning
                              : context.appColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),

                // Action button or selection indicator
                if (location.name == 'Fastest Server')
                  Container(
                    width: 80,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.appColors.primary
                          : context.appColors.cardLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? context.appColors.primary
                            : context.appColors.separator,
                        width: 1,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.isFreePlan || _isLoading
                            ? null
                            : () => _selectServer(location),
                        borderRadius: BorderRadius.circular(10),
                        child: Center(
                          child: _isLoading
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      widget.isFreePlan
                                          ? context.appColors.textTertiary
                                          : (isSelected
                                              ? Colors.white
                                              : context.appColors.cyan),
                                    ),
                                  ),
                                )
                              : Text(
                                  isSelected
                                      ? AppLocalizations.of(context).selected
                                      : AppLocalizations.of(context).connect,
                                  style: TextStyle(
                                    color: widget.isFreePlan
                                        ? context.appColors.textTertiary
                                        : (isSelected
                                            ? Colors.white
                                            : context.appColors.cyan),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  )
                else
                // Selection indicator for regular locations
                if (isSelected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: context.appColors.success,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  )
                else
                  widget.isFreePlan
                      ? Icon(
                          Icons.lock_outline,
                          color: context.appColors.warning,
                          size: 20,
                        )
                      : Icon(
                          Icons.chevron_right,
                          color: context.appColors.textSecondary,
                          size: 24,
                        ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Use actual totalServer from backend instead of mock data
  int _getTotalServerCount() {
    int total = 0;
    for (final location in widget.locations) {
      if (location.name != 'Fastest Server') {
        total += location.totalServer ?? 0;
      }
    }
    return total;
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: context.appColors.cardLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search_off_rounded,
              color: context.appColors.textTertiary,
              size: 40,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.noServersFound,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.tryAdjustingYourSearchTerms,
            style: TextStyle(
              color: context.appColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Build Random Server Button for Free Plan
  Widget _buildRandomServerButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      decoration: BoxDecoration(
        color: context.appColors.pageBottom,
        border: Border(top: BorderSide(color: context.appColors.separator)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: (_isOnCooldown || _isRandomLoading)
                ? null
                : _handleRandomServerChange,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                gradient: _isOnCooldown
                    ? LinearGradient(
                        colors: [
                          context.appColors.card,
                          context.appColors.cardLight
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : LinearGradient(
                        colors: [
                          context.appColors.primary,
                          context.appColors.cyan
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  if (!_isOnCooldown)
                    BoxShadow(
                      color: context.appColors.primary.withValues(alpha: .28),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                ],
              ),
              child: Center(
                child: _isRandomLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.casino_outlined,
                            color: _isOnCooldown
                                ? context.appColors.textTertiary
                                : Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isOnCooldown
                                ? '${AppLocalizations.of(context).waitPrefix} ${_formatCooldownTime(_remainingCooldown)}'
                                : AppLocalizations.of(context)
                                    .randomServerChangeButton,
                            style: TextStyle(
                              color: _isOnCooldown
                                  ? context.appColors.textTertiary
                                  : Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
