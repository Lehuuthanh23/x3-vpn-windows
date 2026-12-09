import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/notifiers/locale/locale_notifier.dart';
import 'package:x3vpn/core/utils/app_platform.dart';
import 'package:x3vpn/pages/vpn/vpn_logic.dart';

/// Quản lý cửa sổ + System Tray cho bản desktop (chạy thật trên Windows).
///
/// - Nút `X` trên title bar: nếu VPN đang kết nối thì chỉ `hide()` để tunnel
///   chạy ngầm dưới khay hệ thống; nếu không thì thoát hẳn.
/// - Icon tray đổi theo trạng thái VPN + menu Mở / Kết nối / Ngắt / Thoát.
/// - "Khởi động cùng Windows" đăng ký Scheduled Task ONLOGON (RunLevel
///   Highest) vì app cần quyền admin (manifest `requireAdministrator`) nên
///   Registry `Run` sẽ bị Windows bỏ qua.
class DesktopWindowService
    with WindowListener, TrayListener {
  DesktopWindowService._();

  static final DesktopWindowService instance = DesktopWindowService._();

  static const String _connectedIcon = 'assets/icon/tray_connected.ico';
  static const String _disconnectedIcon = 'assets/icon/tray_disconnected.ico';
  static const String _logonTaskName = 'X3VPN_StartAtLogon';

  bool _initialized = false;
  bool _trayReady = false;
  bool _vpnConnected = false;
  String? _vpnCountry;
  Timer? _vpnLogicWatch;
  StreamSubscription<int>? _revisionSub;
  StreamSubscription<Locale>? _localeSub;
  Timer? _localeWatch;

  bool get isInitialized => _initialized;

  Future<void> init() async {
    if (!AppPlatform.isDesktop || _initialized) return;
    _initialized = true;

    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(1080, 720),
      minimumSize: Size(420, 680),
      center: true,
      title: 'X3 VPN',
      backgroundColor: Color(0xFF0B132B),
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.show();
      await windowManager.focus();
    });

    // Bắt mọi lần bấm nút `X` để tự quyết định hide hay thoát.
    await windowManager.setPreventClose(true);
    windowManager.addListener(this);

    await _initTray();
    _watchVpnLogic();
    _watchLocale();
  }

  // ---------------------------------------------------------------- window

  @override
  void onWindowClose() {
    if (_vpnConnected) {
      // Giữ tunnel chạy ngầm, app sống tiếp ở System Tray.
      unawaited(windowManager.hide());
    } else {
      unawaited(_reallyClose());
    }
  }

  Future<void> _reallyClose() async {
    await windowManager.setPreventClose(false);
    await windowManager.close();
  }

  Future<void> showAndFocus() async {
    await windowManager.show();
    await windowManager.focus();
  }

  // ------------------------------------------------------------------ tray

  Future<void> _initTray() async {
    try {
      final l10n = await _loadL10n();
      await trayManager.setIcon(_disconnectedIcon);
      await trayManager.setToolTip(l10n.trayDisconnected);
      await trayManager.setContextMenu(_buildMenu(l10n, connected: false));
      trayManager.addListener(this);
      _trayReady = true;
    } catch (error) {
      // Tray là tính năng phụ: không được phép làm chết app nếu lỗi.
      debugPrint('Failed to initialize system tray: $error');
    }
  }

  Future<AppLocalizations> _loadL10n() async {
    return AppLocalizations.delegate.load(LocaleNotifier.initialLocale());
  }

  Menu _buildMenu(AppLocalizations l10n, {required bool connected}) {
    return Menu(
      items: [
        MenuItem(key: 'open', label: l10n.trayOpen),
        MenuItem(
          key: 'toggle',
          label: connected ? l10n.trayDisconnect : l10n.trayConnect,
        ),
        MenuItem.separator(),
        MenuItem(key: 'quit', label: l10n.trayQuit),
      ],
    );
  }

  /// Gọi lại khi người dùng đổi ngôn ngữ để cập nhật nhãn menu tray.
  Future<void> refreshTrayLocalization() async {
    if (!AppPlatform.isDesktop || !_trayReady) return;
    try {
      final l10n = await _loadL10n();
      await trayManager.setToolTip(_vpnConnected
          ? _connectedTooltip(l10n)
          : l10n.trayDisconnected);
      await trayManager.setContextMenu(
        _buildMenu(l10n, connected: _vpnConnected),
      );
    } catch (error) {
      debugPrint('Failed to refresh tray localization: $error');
    }
  }

  String _connectedTooltip(AppLocalizations l10n) {
    final country = _vpnCountry;
    return country == null || country.isEmpty
        ? l10n.trayConnected
        : '${l10n.trayConnected} ($country)';
  }

  @override
  void onTrayIconMouseUp() {
    unawaited(showAndFocus());
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'open':
        unawaited(showAndFocus());
      case 'toggle':
        unawaited(_toggleVpn());
      case 'quit':
        unawaited(quit());
    }
  }

  Future<void> _toggleVpn() async {
    final vpn = Get.isRegistered<VpnLogic>() ? Get.find<VpnLogic>() : null;
    if (vpn == null) return;
    if (vpn.status.isConnected) {
      await vpn.disconnect();
    } else {
      await vpn.connect();
    }
  }

  /// Ngắt VPN sạch, gỡ tray, rồi tắt app (dùng cho "Quit X3 VPN").
  Future<void> quit() async {
    try {
      final vpn = Get.isRegistered<VpnLogic>() ? Get.find<VpnLogic>() : null;
      if (vpn != null && vpn.status.isConnected) {
        await vpn.disconnect();
      }
    } catch (error) {
      debugPrint('Error while quitting (VPN disconnect): $error');
    }
    _revisionSub?.cancel();
    _localeSub?.cancel();
    _vpnLogicWatch?.cancel();
    _localeWatch?.cancel();
    try {
      await trayManager.destroy();
    } catch (_) {}
    await _reallyClose();
  }

  // ------------------------------------------------------ VPN state -> tray

  void _watchVpnLogic() {
    if (_revisionSub != null || _vpnLogicWatch != null) return;
    // VpnLogic được tạo bởi HomeBinding (sau splash) nên poll cho tới khi có.
    _vpnLogicWatch = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!Get.isRegistered<VpnLogic>()) return;
      timer.cancel();
      _vpnLogicWatch = null;
      final vpn = Get.find<VpnLogic>();
      _syncTrayWithVpn(vpn);
      _revisionSub = vpn.revision.stream.listen(
        (_) => _syncTrayWithVpn(vpn),
      );
    });
  }

  void _watchLocale() {
    if (_localeSub != null || _localeWatch != null) return;
    _localeWatch = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!Get.isRegistered<LocaleNotifier>()) return;
      timer.cancel();
      _localeWatch = null;
      _localeSub = Get.find<LocaleNotifier>().localeRx.stream.listen((_) {
        unawaited(refreshTrayLocalization());
      });
    });
  }

  void _syncTrayWithVpn(VpnLogic vpn) {
    final connected = vpn.status.isConnected;
    final country = vpn.selectedLocation.name;
    if (connected == _vpnConnected && country == _vpnCountry) return;
    _vpnConnected = connected;
    _vpnCountry = country;
    if (!_trayReady) return;
    unawaited(_applyTrayState(connected, country));
  }

  Future<void> _applyTrayState(bool connected, String? country) async {
    try {
      final l10n = await _loadL10n();
      await trayManager.setIcon(
        connected ? _connectedIcon : _disconnectedIcon,
      );
      await trayManager.setToolTip(
        connected ? _connectedTooltip(l10n) : l10n.trayDisconnected,
      );
      await trayManager.setContextMenu(_buildMenu(l10n, connected: connected));
    } catch (error) {
      debugPrint('Failed to update tray state: $error');
    }
  }

  // ---------------------------------------------- launch at startup (Win)

  /// "Khởi động cùng Windows". Trên Windows app cần UAC (requireAdministrator)
  /// nên dùng Scheduled Task ONLOGON quyền Highest thay vì Registry `Run`.
  static Future<bool> isLaunchAtStartupEnabled() async {
    if (!AppPlatform.isWindows) return false;
    try {
      final result = await Process.run(
        'schtasks',
        ['/Query', '/TN', _logonTaskName],
      );
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> setLaunchAtStartup(bool enabled) async {
    if (!AppPlatform.isWindows) return false;
    try {
      if (enabled) {
        return await _registerLogonTask();
      }
      await Process.run('schtasks', ['/Delete', '/TN', _logonTaskName, '/F']);
      return true;
    } catch (error) {
      debugPrint('Failed to set launch at startup: $error');
      return false;
    }
  }

  static Future<bool> _registerLogonTask() async {
    final exe = Platform.resolvedExecutable;
    const command =
        "\$a = New-ScheduledTaskAction -Execute 'EXE'; "
        "\$t = New-ScheduledTaskTrigger -AtLogOn; "
        "Register-ScheduledTask -TaskName 'TASK' -Action \$a -Trigger \$t "
        '-RunLevel Highest -Force | Out-Null';
    final ps = command
        .replaceAll('EXE', exe)
        .replaceAll('TASK', _logonTaskName);
    final result = await Process.run(
      'powershell',
      ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', ps],
    );
    if (result.exitCode != 0) {
      debugPrint('Failed to register logon task: ${result.stderr}');
      return false;
    }
    return true;
  }
}
