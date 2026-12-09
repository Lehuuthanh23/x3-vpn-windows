import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/theme/modern_colors.dart';
import 'package:x3vpn/pages/vpn/vpn_logic.dart';
import 'package:x3vpn/routes/app_routes.dart';
import 'package:x3vpn/widgets/language_selector_button.dart';

/// Thanh điều hướng bên trái cho cửa sổ desktop (>= 840px).
///
/// Thay thế `CustomNavigationBar` + `CenterNavButton` ở dạng bottom bar khi
/// cửa sổ đủ rộng. Giữ đúng 4 icon SVG + nút VPN nổi bật (gradient vàng)
/// đồng bộ với `CenterNavButton`.
class DesktopSidebar extends StatelessWidget {
  final String currentRoute;
  final ValueChanged<String> onRouteChanged;

  const DesktopSidebar({
    super.key,
    required this.currentRoute,
    required this.onRouteChanged,
  });

  static const double width = 240;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: width,
      color: colors.card,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: colors.separator, width: 1),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildHeader(context),
              const SizedBox(height: 28),
              _buildVpnButton(context),
              const SizedBox(height: 10),
              for (final item in _navItems) _buildNavItem(context, item),
              const Spacer(),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  static const _navItems = [
    _SidebarNavItem(AppRoutes.ipCheckScreen, 'assets/icon/ic_ip_check.svg'),
    _SidebarNavItem(AppRoutes.speedTestScreen, 'assets/icon/ic_speed_test.svg'),
    _SidebarNavItem(AppRoutes.packagesScreen, 'assets/icon/ic_package.svg'),
    _SidebarNavItem(AppRoutes.profileScreen, 'assets/icon/ic_account.svg'),
  ];

  Widget _buildHeader(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/icon/x3appIcon.png',
              width: 34,
              height: 34,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'X3 VPN',
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const _VpnStatusDot(),
        ],
      ),
    );
  }

  Widget _buildVpnButton(BuildContext context) {
    final colors = context.appColors;
    final isSelected = currentRoute == AppRoutes.vpnScreen;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onRouteChanged(AppRoutes.vpnScreen),
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: isSelected
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          ModernColors.surfaceBadgeEnd,
                          Color(0xFFF08A4B),
                        ],
                      )
                    : null,
                color: isSelected ? null : colors.cardLight,
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : colors.separator,
                ),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/icon/ic_power.svg',
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(
                      isSelected
                          ? const Color(0xFF2A1A05)
                          : colors.cyan,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    L10n.of(context).navVpn,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF2A1A05)
                          : colors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, _SidebarNavItem item) {
    final colors = context.appColors;
    final isSelected = currentRoute == item.route;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onRouteChanged(item.route),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: isSelected ? colors.cardLight : Colors.transparent,
              border: Border.all(
                color: isSelected ? colors.cyan.withOpacity(.5) : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  item.iconAsset,
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(
                    isSelected ? colors.cyan : colors.textSecondary,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  item.label(context),
                  style: TextStyle(
                    color: isSelected ? colors.cyan : colors.textSecondary,
                    fontSize: 14,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(alignment: Alignment.centerLeft, child: const LanguageSelectorButton()),
          const SizedBox(height: 12),
          Text(
            'Version $kAppVersion',
            style: TextStyle(color: colors.textTertiary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavItem {
  const _SidebarNavItem(this.route, this.iconAsset);

  final String route;
  final String iconAsset;

  String label(BuildContext context) {
    switch (route) {
      case AppRoutes.ipCheckScreen:
        return L10n.of(context).navIpCheck;
      case AppRoutes.speedTestScreen:
        return L10n.of(context).speedTest;
      case AppRoutes.packagesScreen:
        return L10n.of(context).navPackages;
      case AppRoutes.profileScreen:
        return L10n.of(context).navProfile;
      default:
        return '';
    }
  }
}

/// Chấm trạng thái VPN: xanh khi đang kết nối, xám khi chưa.
class _VpnStatusDot extends StatelessWidget {
  const _VpnStatusDot();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final registered = Get.isRegistered<VpnLogic>();
      final connected =
          registered ? Get.find<VpnLogic>().status.isConnected : false;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: connected ? colors.success : colors.textTertiary,
          boxShadow: connected
              ? [
                  BoxShadow(
                    color: colors.success.withOpacity(.6),
                    blurRadius: 8,
                  )
                ]
              : null,
        ),
      );
    });
  }
}

/// Lấy từ pubspec `version: 1.0.5+27` — giữ đồng bộ khi release.
const String kAppVersion = '1.0.5';
