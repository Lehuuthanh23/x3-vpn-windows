import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/core/utils/app_platform.dart';
import 'package:x3vpn/pages/app_white_list/app_white_list_view.dart';
import 'package:x3vpn/pages/home/home_logic.dart';
import 'package:x3vpn/pages/ip_check/ip_check_view.dart';
import 'package:x3vpn/pages/profile/account_info_view.dart';
import 'package:x3vpn/pages/purchase_package/purchase_package_view.dart';
import 'package:x3vpn/pages/speed_test/speed_test_view.dart';
import 'package:x3vpn/pages/vpn/vpn_view.dart';
import 'package:x3vpn/routes/app_routes.dart';
import 'package:x3vpn/widgets/base_page.dart';
import 'package:x3vpn/widgets/desktop_sidebar.dart';
import 'package:x3vpn/widgets/shared/navigation_bar.dart';

/// Application shell: it owns tab navigation only.
///
/// The VPN page has its own lifecycle, controller and binding under
/// `pages/vpn`, keeping tunnel state independent from the Home navigation.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static void notifySubscriptionChanged() {
    VpnScreen.notifySubscriptionChanged();
  }

  /// Breakpoint để chuyển từ bottom-bar (mobile / cửa sổ hẹp) sang
  /// sidebar (desktop). Cửa sổ Windows co nhỏ dưới ngưỡng này sẽ tự quay
  /// về layout mobile.
  static const double _desktopBreakpoint = 840;

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<HomeLogic>();
    return Obx(() {
      final currentRoute = logic.currentRoute.value;
      final screen = switch (currentRoute) {
        AppRoutes.ipCheckScreen => const QuickTestScreen(),
        AppRoutes.speedTestScreen => const SpeedTestScreen(),
        AppRoutes.packagesScreen => PackageScreen(
            onNavigateBack: () => logic.changeSection(AppRoutes.vpnScreen),
          ),
        AppRoutes.profileScreen => const AccountInfoScreen(),
        AppRoutes.appAllow => const AppAllow(),
        _ => const VpnScreen(),
      };

      return LayoutBuilder(
        builder: (context, constraints) {
          final isDesktopLayout =
              AppPlatform.isDesktop && constraints.maxWidth >= _desktopBreakpoint;
          if (isDesktopLayout) {
            return _buildDesktopShell(
              context,
              screen: screen,
              currentRoute: currentRoute,
              onRouteChanged: logic.changeSection,
            );
          }
          return _buildMobileShell(
            context,
            screen: screen,
            currentRoute: currentRoute,
            onRouteChanged: logic.changeSection,
          );
        },
      );
    });
  }

  /// Layout mobile: bottom bar + nút VPN nổi giữa (giữ nguyên 100%).
  Widget _buildMobileShell(
    BuildContext context, {
    required Widget screen,
    required String currentRoute,
    required ValueChanged<String> onRouteChanged,
  }) {
    return BasePage(
      backgroundColor: context.appColors.pageBottom,
      safeAreaTop: false,
      body: KeyedSubtree(key: ValueKey(currentRoute), child: screen),
      floatingActionButton: CenterNavButton(
        isSelected: currentRoute == AppRoutes.vpnScreen,
        onPressed: () => onRouteChanged(AppRoutes.vpnScreen),
      ),
      floatingActionButtonLocation: const CenterNavButtonLocation(),
      showBottomNavigationBar: true,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // const VpnGuestBottomBanner(),
          CustomNavigationBar(
            currentRoute: currentRoute,
            onRouteChanged: onRouteChanged,
          ),
        ],
      ),
    );
  }

  /// Layout desktop: sidebar trái + vùng nội dung căn giữa (max 760px).
  Widget _buildDesktopShell(
    BuildContext context, {
    required Widget screen,
    required String currentRoute,
    required ValueChanged<String> onRouteChanged,
  }) {
    final colors = context.appColors;
    return Row(
      children: [
        DesktopSidebar(
          currentRoute: currentRoute,
          onRouteChanged: onRouteChanged,
        ),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: colors.pageGradient),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: KeyedSubtree(key: ValueKey(currentRoute), child: screen),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
