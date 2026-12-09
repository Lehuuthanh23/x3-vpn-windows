import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/utils/app_platform.dart';
import 'package:x3vpn/core/theme/modern_colors.dart';
import 'package:x3vpn/pages/app_white_list/app_white_list_logic.dart';
import 'package:x3vpn/pages/app_white_list/models/selectable_app_info.dart';
import 'package:x3vpn/widgets/shared/animated_gradient_background.dart';
import 'package:x3vpn/widgets/shared/custom_dialog.dart';
import 'package:x3vpn/widgets/base_page.dart';

class AppAllow extends StatefulWidget {
  const AppAllow({super.key});

  @override
  State<AppAllow> createState() => _AppAllowState();
}

class _AppAllowState extends State<AppAllow>
    with SingleTickerProviderStateMixin {
  late final AppWhiteListLogic _logic;
  bool get _isLoading => _logic.isLoading;
  List<SelectableAppInfo> get _filteredAndSortedApps =>
      _logic.filteredAndSortedApps;
  TextEditingController get _searchController => _logic.searchController;
  TunnelingMode get _currentMode => _logic.currentMode;
  TunnelingMode get _initialMode => _logic.initialMode;
  SortOption get _currentSortOption => _logic.currentSortOption;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  @override
  void initState() {
    super.initState();
    _logic = Get.find<AppWhiteListLogic>();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutQuart,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges(dynamic localizations) =>
      _logic.saveChanges(context, localizations);
  void _filterAndSortApps() => _logic.filterAndSortApps();
  void _selectAll() => _logic.selectAll();
  void _deselectAll() => _logic.deselectAll();

  // --- UI BUILDERS ---

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GetBuilder<AppWhiteListLogic>(
      autoRemove: false, // The route binding owns the controller, not this tab.
      builder: (_) => BasePage(
        extendBodyBehindAppBar: true,
        title: l.splitTunnelingTitle,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline_rounded,
                color: context.appColors.textPrimary),
            onPressed: () => _showHelpDialog(context, l),
          ),
        ],
        body: AnimatedGradientBackground(
          child: SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  if (AppPlatform.isWindows) _buildWindowsNote(l),
                  _buildModeSelector(l),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      transitionBuilder: (child, animation) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.05),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          )),
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: _isLoading
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularProgressIndicator(
                                    color: context.appColors.textPrimary,
                                    strokeWidth: 3,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    l.loadingApplications,
                                    style: TextStyle(
                                      color: context.appColors.textSecondary,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : _buildContentForMode(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: _buildSaveChangesButton(l),
      ),
    );
  }

  void _showHelpDialog(BuildContext context, l) {
    CustomDialog.show<void>(
      context: context,
      icon: Icons.help_outline_rounded,
      title: l.splitTunnelingHelp,
      message: l.splitTunnelingHelpDescription,
      primaryText: l.gotIt,
    );
  }

  /// Trên Windows, `wireguard-windows` không hỗ trợ phân luồng theo app
  /// (ExcludedApplications) nên toàn bộ lưu lượng đi qua VPN.
  Widget _buildWindowsNote(l) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: context.appColors.warning.withValues(alpha: .10),
        border: Border.all(
          color: context.appColors.warning.withValues(alpha: .30),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: context.appColors.warning,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l.splitTunnelingWindowsNote,
              style: TextStyle(
                color: context.appColors.textPrimary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSelector(l) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.tealAccent.withOpacity(0.3),
                        Colors.blueAccent.withOpacity(0.3),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(
                    Icons.route_rounded,
                    color: context.appColors.textPrimary.withOpacity(0.9),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  l.tunnelingMode,
                  style: TextStyle(
                    color: context.appColors.textPrimary.withOpacity(0.95),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          // Modern pill-shaped toggle with glassmorphism and glowing accent
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              height: 62,
              width: 320,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: LinearGradient(
                  colors: [
                    context.appColors.textPrimary.withOpacity(0.18),
                    Colors.blueGrey.withOpacity(0.15),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                    color: context.appColors.textPrimary.withOpacity(0.11),
                    width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: ModernColors.accent.withOpacity(0.25),
                    blurRadius: 24,
                    spreadRadius: 2,
                    offset: const Offset(0, 8),
                  ),
                ],
                backgroundBlendMode: BlendMode.overlay,
              ),
              child: Stack(
                children: [
                  // Animated glowing indicator
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    alignment: _currentMode == TunnelingMode.all
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(
                      width: 148,
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        gradient: LinearGradient(
                          colors: _currentMode == TunnelingMode.all
                              ? [
                                  const Color(0xFF1A6A4A),
                                  ModernColors.accent.withOpacity(0.8)
                                ]
                              : [
                                  const Color(0xFF2A4A7A),
                                  Colors.lightBlueAccent.withOpacity(0.7)
                                ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _currentMode == TunnelingMode.all
                                ? const Color(0xFF1A6A4A).withOpacity(0.25)
                                : const Color(0xFF2A4A7A).withOpacity(0.25),
                            blurRadius: 18,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (_currentMode != TunnelingMode.all) {
                              _logic.setMode(TunnelingMode.all);
                              HapticFeedback.mediumImpact();
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeInOut,
                            padding: const EdgeInsets.symmetric(vertical: 0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              color: Colors.transparent,
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedScale(
                                    scale: _currentMode == TunnelingMode.all
                                        ? 1.15
                                        : 1.0,
                                    duration: const Duration(milliseconds: 350),
                                    curve: Curves.elasticOut,
                                    child: Icon(
                                      Icons.shield_rounded,
                                      color: _currentMode == TunnelingMode.all
                                          ? Theme.of(context)
                                              .colorScheme
                                              .onPrimary
                                          : context.appColors.textSecondary,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  AnimatedDefaultTextStyle(
                                    duration: const Duration(milliseconds: 320),
                                    style: TextStyle(
                                      color: _currentMode == TunnelingMode.all
                                          ? Theme.of(context)
                                              .colorScheme
                                              .onPrimary
                                          : context.appColors.textSecondary,
                                      fontWeight:
                                          _currentMode == TunnelingMode.all
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                      fontSize: 16,
                                      letterSpacing: 0.2,
                                    ),
                                    child: Text(l.allowAll),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (_currentMode != TunnelingMode.specific) {
                              _logic.setMode(TunnelingMode.specific);
                              HapticFeedback.mediumImpact();
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeInOut,
                            padding: const EdgeInsets.symmetric(vertical: 0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              color: Colors.transparent,
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedScale(
                                    scale:
                                        _currentMode == TunnelingMode.specific
                                            ? 1.15
                                            : 1.0,
                                    duration: const Duration(milliseconds: 350),
                                    curve: Curves.elasticOut,
                                    child: Icon(
                                      Icons.tune_rounded,
                                      color:
                                          _currentMode == TunnelingMode.specific
                                              ? Theme.of(context)
                                                  .colorScheme
                                                  .onPrimary
                                              : context.appColors.textSecondary,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  AnimatedDefaultTextStyle(
                                    duration: const Duration(milliseconds: 320),
                                    style: TextStyle(
                                      color:
                                          _currentMode == TunnelingMode.specific
                                              ? Theme.of(context)
                                                  .colorScheme
                                                  .onPrimary
                                              : context.appColors.textSecondary,
                                      fontWeight:
                                          _currentMode == TunnelingMode.specific
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                      fontSize: 16,
                                      letterSpacing: 0.2,
                                    ),
                                    child: Text(l.custom),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: _currentMode == TunnelingMode.all
                ? Container(
                    key: const ValueKey('all_mode'),
                    margin: const EdgeInsets.only(top: 12, left: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: context.appColors.success.withValues(alpha: .12),
                      border: Border.all(
                          color:
                              context.appColors.success.withValues(alpha: .28)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.appColors.success
                                .withValues(alpha: .18),
                          ),
                          child: Icon(
                            Icons.check_circle_outline_rounded,
                            size: 16,
                            color: Colors.greenAccent.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l.allAppsProtectedStatus,
                          style: TextStyle(
                            color: Colors.greenAccent.withOpacity(0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(
                    key: const ValueKey('custom_mode'),
                    margin: const EdgeInsets.only(top: 12, left: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: context.appColors.primary.withValues(alpha: .10),
                      border: Border.all(
                          color:
                              context.appColors.primary.withValues(alpha: .24)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.appColors.primary
                                .withValues(alpha: .16),
                          ),
                          child: Icon(
                            Icons.filter_list_rounded,
                            size: 16,
                            color: Colors.lightBlueAccent.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l.selectedAppsBypassVpn,
                          style: TextStyle(
                            color: Colors.lightBlueAccent.withOpacity(0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // _buildModeOption is now merged into _buildModeSelector as part of the new pill toggle UI

  Widget _buildContentForMode() {
    // Hiển thị nội dung dựa trên chế độ hiện tại
    return _currentMode == TunnelingMode.all
        ? _buildAllowAllStatusPanel()
        : _buildSpecificAppsUI();
  }

  Widget _buildAllowAllStatusPanel() {
    final l = AppLocalizations.of(context);
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24.0),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Card(
          margin: EdgeInsets.zero,
          color: context.appColors.card.withValues(alpha: .92),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
                color: context.appColors.textPrimary.withOpacity(0.1),
                width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ModernColors.accent.withOpacity(0.1),
                    border: Border.all(color: ModernColors.accent, width: 2),
                  ),
                  child: Icon(
                    Icons.shield_rounded,
                    color: ModernColors.accent,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l.universalProtectionMode,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l.universalProtectionDescription,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.appColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: context.appColors.textPrimary.withOpacity(0.06),
                    border: Border.all(
                        color: context.appColors.textPrimary.withOpacity(0.1),
                        width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.green.withOpacity(0.15),
                        ),
                        child: const Icon(
                          Icons.check_circle_outline_rounded,
                          color: Colors.green,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l.allAppsProtectedStatus,
                          style: TextStyle(
                            color: context.appColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecificAppsUI() {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        _buildSearchAndActionsBar(),
        Expanded(
          child: _filteredAndSortedApps.isEmpty
              ? _buildEmptySearchResults(l)
              : _buildAppList(l),
        ),
      ],
    );
  }

  Widget _buildSearchAndActionsBar() {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: context.appColors.card.withValues(alpha: .92),
          border:
              Border.all(color: context.appColors.textPrimary.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                color: context.appColors.textPrimary.withOpacity(0.7),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => _filterAndSortApps(),
                  style: TextStyle(
                    color: context.appColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    hintText: l.searchApplications,
                    hintStyle: TextStyle(
                      color: context.appColors.textPrimary.withOpacity(0.5),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (_searchController.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    _filterAndSortApps();
                    HapticFeedback.lightImpact();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.appColors.textPrimary.withOpacity(0.1),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      color: context.appColors.textPrimary.withOpacity(0.8),
                      size: 16,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              _buildSortButton(),
              const SizedBox(width: 8),
              _buildSelectButton(l),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortButton() {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<SortOption>(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _currentSortOption != SortOption.nameAsc
              ? ModernColors.accent.withOpacity(0.15)
              : context.appColors.textPrimary.withOpacity(0.1),
          border: Border.all(
            color: _currentSortOption != SortOption.nameAsc
                ? ModernColors.accent.withOpacity(0.3)
                : context.appColors.textPrimary.withOpacity(0.05),
            width: 1,
          ),
        ),
        child: Icon(
          Icons.sort_rounded,
          color: _currentSortOption != SortOption.nameAsc
              ? ModernColors.accent
              : context.appColors.textPrimary.withOpacity(0.8),
          size: 18,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: context.appColors.card,
      elevation: 8,
      offset: const Offset(0, 8),
      position: PopupMenuPosition.under,
      onSelected: (SortOption option) {
        _logic.setSortOption(option);
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: SortOption.nameAsc,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentSortOption == SortOption.nameAsc
                        ? ModernColors.accent.withOpacity(0.2)
                        : context.appColors.textPrimary.withOpacity(0.1),
                  ),
                  child: Icon(
                    Icons.arrow_upward_rounded,
                    color: _currentSortOption == SortOption.nameAsc
                        ? ModernColors.accent
                        : context.appColors.textSecondary,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  l.nameAsc,
                  style: TextStyle(
                    color: _currentSortOption == SortOption.nameAsc
                        ? ModernColors.accent
                        : context.appColors.textPrimary,
                    fontWeight: _currentSortOption == SortOption.nameAsc
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
        PopupMenuItem(
          value: SortOption.nameDesc,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentSortOption == SortOption.nameDesc
                        ? ModernColors.accent.withOpacity(0.2)
                        : context.appColors.textPrimary.withOpacity(0.1),
                  ),
                  child: Icon(
                    Icons.arrow_downward_rounded,
                    color: _currentSortOption == SortOption.nameDesc
                        ? ModernColors.accent
                        : context.appColors.textSecondary,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  l.nameDesc,
                  style: TextStyle(
                    color: _currentSortOption == SortOption.nameDesc
                        ? ModernColors.accent
                        : context.appColors.textPrimary,
                    fontWeight: _currentSortOption == SortOption.nameDesc
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
        PopupMenuItem(
          value: SortOption.status,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentSortOption == SortOption.status
                        ? ModernColors.accent.withOpacity(0.2)
                        : context.appColors.textPrimary.withOpacity(0.1),
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: _currentSortOption == SortOption.status
                        ? ModernColors.accent
                        : context.appColors.textSecondary,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  l.status,
                  style: TextStyle(
                    color: _currentSortOption == SortOption.status
                        ? ModernColors.accent
                        : context.appColors.textPrimary,
                    fontWeight: _currentSortOption == SortOption.status
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectButton(l) {
    return PopupMenuButton<String>(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.appColors.textPrimary.withOpacity(0.1),
          border: Border.all(
            color: context.appColors.textPrimary.withOpacity(0.05),
            width: 1,
          ),
        ),
        child: Icon(
          Icons.more_horiz_rounded,
          color: context.appColors.textPrimary.withOpacity(0.8),
          size: 18,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: context.appColors.card,
      elevation: 8,
      offset: const Offset(0, 8),
      position: PopupMenuPosition.under,
      onSelected: (String option) {
        if (option == 'select_all') {
          _selectAll();
        } else if (option == 'deselect_all') {
          _deselectAll();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'select_all',
          child: Row(
            children: [
              Icon(Icons.select_all,
                  color: context.appColors.textSecondary, size: 18),
              const SizedBox(width: 12),
              Text(l.selectAll,
                  style: TextStyle(color: context.appColors.textPrimary)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'deselect_all',
          child: Row(
            children: [
              Icon(Icons.deselect,
                  color: context.appColors.textSecondary, size: 18),
              const SizedBox(width: 12),
              Text(l.deselectAll,
                  style: TextStyle(color: context.appColors.textPrimary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySearchResults(l) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: context.appColors.textPrimary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            l.noApplicationsFound,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: context.appColors.textPrimary.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.tryAdjustingSearch,
            style: TextStyle(
              fontSize: 16,
              color: context.appColors.textPrimary.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppList(l) {
    if (_filteredAndSortedApps.isEmpty) {
      return _buildEmptySearchResults(l);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ' ${_filteredAndSortedApps.length} ${l.applicationsCount}',
                style: TextStyle(
                  color: context.appColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Divider(height: 24, color: context.appColors.separator),
        Expanded(
          // Tối ưu hóa ListView cho danh sách lớn (100+ apps)
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filteredAndSortedApps.length,
            // Cải thiện hiệu suất cho danh sách lớn
            itemExtent: 64, // Chiều cao cố định cho mỗi item
            cacheExtent: 500, // Tăng cache để cuộn mượt hơn
            addAutomaticKeepAlives: false,
            addRepaintBoundaries: false,
            itemBuilder: (context, index) {
              final app = _filteredAndSortedApps[index];
              return _buildAppListItem(app);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAppListItem(SelectableAppInfo app) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: app.isWhitelisted
            ? context.appColors.success.withValues(alpha: .12)
            : context.appColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: app.isWhitelisted
                ? context.appColors.success.withValues(alpha: .42)
                : context.appColors.separator,
            width: 1.2,
          ),
        ),
        child: ListTile(
          onTap: () {
            _logic.toggleApp(app);
            HapticFeedback.lightImpact();
          },
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          title: Text(
            app.appName,
            style: TextStyle(
              color: context.appColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: _buildStandardSwitch(app.isWhitelisted, (value) async {
            // Log thông tin chi tiết về app đang được thao tác
            print(
                'App toggle: ${app.appName} (ID: ${app.idAllowApp}), New state: $value');
            await _logic.setAppEnabled(app, value);
            HapticFeedback.lightImpact();
          }),
        ),
      ),
    );
  }

  Widget _buildStandardSwitch(bool value, ValueChanged<bool> onChanged) {
    return Transform.scale(
      scale: 0.8, // Điều chỉnh kích thước phù hợp
      child: CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: const Color(0xFF2A8A6A),
        inactiveTrackColor:
            context.appColors.textTertiary.withValues(alpha: .3),
        thumbColor: context.appColors.textPrimary,
      ),
    );
  }

  // Không cần biến theo dõi tab nữa vì nút SaveChanges luôn hiển thị khi có thay đổi

  Widget _buildSaveChangesButton(l) {
    // Only show the button if the current mode is different from the initial mode
    bool shouldShowButton = _currentMode != _initialMode;

    // Always show the button when there are changes, regardless of which tab is active
    // This ensures users can always save their changes
    bool showButton = shouldShowButton;

    return AnimatedOpacity(
      opacity: showButton ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: showButton
          ? Padding(
              padding: const EdgeInsets.only(bottom: 24.0, right: 20.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: ModernColors.accent.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: FloatingActionButton.extended(
                  onPressed: () {
                    // Add haptic feedback
                    HapticFeedback.mediumImpact();
                    _saveChanges(l);
                  },
                  backgroundColor: ModernColors.accent,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  extendedPadding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  icon: const Icon(
                    Icons.save_rounded,
                    size: 24,
                  ),
                  label: Text(
                    l.saveChanges,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
