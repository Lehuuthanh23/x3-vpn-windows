import 'dart:async';
import 'dart:io' show Process;

import 'package:flutter/foundation.dart';
import 'package:wireguard_flutter/wireguard_flutter.dart';
import 'package:wireguard_flutter/wireguard_flutter_platform_interface.dart';
import 'package:x3vpn/core/utils/app_platform.dart';

class VpnService {
  static const _connectionTimeout = Duration(seconds: 15);
  static const _stagePollInterval = Duration(milliseconds: 250);

  /// Windows: `wireguard.exe /uninstalltunnelservice` có thể trả về trước khi
  /// adapter Wintun tháo xong route/DNS, nên chờ thêm tối đa chừng này lâu.
  static const _windowsStopTimeout = Duration(seconds: 8);

  /// Windows: sau khi stage == connected, bảng định tuyến cần một khoảng nghỉ
  /// ngắn trước khi caller gửi request kiểm tra IP đầu tiên.
  static const _windowsRouteSettle = Duration(milliseconds: 500);

  /// Emits only stable native tunnel states. Transitional stages such as
  /// connecting/reconnecting are deliberately ignored so they cannot make the
  /// UI flash back to disconnected while iOS is changing routes.
  Stream<bool> get connectionChanges {
    return WireGuardFlutter.instance.vpnStageSnapshot
        .where(
          (stage) =>
              stage == VpnStage.connected ||
              stage == VpnStage.disconnected ||
              stage == VpnStage.noConnection ||
              stage == VpnStage.denied ||
              stage == VpnStage.exiting,
        )
        .map((stage) => stage == VpnStage.connected)
        .distinct();
  }

  Future<void> refreshConnectionStage() async {
    final wireguard = WireGuardFlutter.instance;
    await wireguard.initialize(interfaceName: 'x3');
    await wireguard.refreshStage();
  }

  /// Get the actual VPN connection status from the system
  /// This persists across app restarts unlike the in-memory _isConnected variable
  Future<bool> isConnected() async {
    try {
      final wireguard = WireGuardFlutter.instance;
      await wireguard.initialize(
        interfaceName: 'x3',
      );

      final stage = await wireguard.stage();
      return stage == VpnStage.connected;
    } catch (e) {
      print('Failed to get VPN status: $e');
      return false;
    }
  }

  /// Windows (Phương án A — UI chạy bằng quyền Admin): tiến trình cần quyền
  /// Administrator để tạo/gỡ Windows Service `WireGuardTunnel$x3`. Trả về
  /// `true` trên mobile vì nền tảng đó không cần kiểm tra này.
  Future<bool> isAdministrator() async {
    if (!AppPlatform.isWindows) return true;
    try {
      // `net session` chỉ chạy được khi tiến trình có quyền quản trị.
      final result = await Process.run('net', ['session']);
      return result.exitCode == 0;
    } catch (e) {
      debugPrint('Failed to check admin rights: $e');
      return false;
    }
  }

  /// Lọc các trường chỉ tồn tại trên Android (split tunneling theo app) để
  /// `wireguard-windows` không từ chối parse config.
  String _sanitizeConfigForWindows(String config) {
    if (!AppPlatform.isWindows) return config;
    return config
        .split('\n')
        .where(
          (line) =>
              !line.trimLeft().startsWith('ExcludedApplications') &&
              !line.trimLeft().startsWith('IncludedApplications') &&
              !line.trimLeft().startsWith('FirewallMark'),
        )
        .join('\n');
  }

  /// Trước khi `startVpn()` mới, nếu service cũ đang trong quá trình dừng
  /// (disconnecting/exiting) thì chờ về trạng thái idle để không tranh chấp
  /// tunnel.
  Future<void> _waitUntilIdleOnWindows(
    WireGuardFlutterInterface wireguard,
  ) async {
    if (!AppPlatform.isWindows) return;
    final deadline = DateTime.now().add(_windowsStopTimeout);
    while (DateTime.now().isBefore(deadline)) {
      final stage = await wireguard.stage();
      if (stage == VpnStage.disconnecting || stage == VpnStage.exiting) {
        await Future<void>.delayed(_stagePollInterval);
        continue;
      }
      return;
    }
  }

  Future<bool> connect(String config) async {
    try {
      final wireguard = WireGuardFlutter.instance;
      await wireguard.initialize(
        interfaceName: 'x3',
      );

      if (AppPlatform.isWindows && !await isAdministrator()) {
        debugPrint(
            'Refusing to start WireGuard tunnel: process is not elevated.');
        return false;
      }

      await _waitUntilIdleOnWindows(wireguard);

      await wireguard.startVpn(
          serverAddress: "x3vpn.com",
          wgQuickConfig: _sanitizeConfigForWindows(config),
          providerBundleIdentifier: "com.x3vpn.x3app.tunnels");

      // startVpn only submits the tunnel request. On iOS it can complete while
      // NetworkExtension is still installing the VPN route. Do not expose a
      // connected state to the UI until the native tunnel confirms it.
      final deadline = DateTime.now().add(_connectionTimeout);
      while (DateTime.now().isBefore(deadline)) {
        final stage = await wireguard.stage();
        if (stage == VpnStage.connected) {
          // Give URLSession/Darwin networking a brief moment to observe the
          // new default route before callers start their first IP request.
          // Windows cài route/DNS qua Wintun chậm hơn, cần nghỉ lâu hơn.
          await Future<void>.delayed(AppPlatform.isWindows
              ? _windowsRouteSettle
              : const Duration(milliseconds: 350));
          return true;
        }
        if (stage == VpnStage.denied || stage == VpnStage.exiting) {
          return false;
        }
        await Future<void>.delayed(_stagePollInterval);
      }

      print('VPN connection timed out before reaching connected stage');
      return false;
    } catch (e) {
      print('Failed to connect: $e');
      return false;
    }
  }

  Future<bool> disconnect() async {
    try {
      final wireguard = WireGuardFlutter.instance;
      await wireguard.initialize(
        interfaceName: 'x3',
      );

      await wireguard.stopVpn();

      if (AppPlatform.isWindows) {
        await _waitUntilDisconnected(wireguard);
      }
      return true;
    } catch (e) {
      print('Failed to disconnect: $e');
      return false;
    }
  }

  /// Polling `stage()` cho tới khi tunnel Windows thực sự về trạng thái idle.
  /// Nếu không chờ, `connect()` ngay sau đó có thể bị từ chối vì service
  /// vẫn đang gỡ adapter Wintun.
  Future<void> _waitUntilDisconnected(WireGuardFlutterInterface wireguard) async {
    final deadline = DateTime.now().add(_windowsStopTimeout);
    while (DateTime.now().isBefore(deadline)) {
      try {
        final stage = await wireguard.stage();
        if (stage != VpnStage.connected &&
            stage != VpnStage.connecting &&
            stage != VpnStage.disconnecting) {
          return;
        }
      } catch (e) {
        debugPrint('Stage poll failed while waiting for tunnel shutdown: $e');
      }
      await Future<void>.delayed(_stagePollInterval);
    }
    debugPrint('Timed out waiting for the Windows tunnel to shut down');
  }

  /// Get detailed connection status information
  Future<VpnStage> getConnectionStage() async {
    try {
      final wireguard = WireGuardFlutter.instance;
      await wireguard.initialize(
        interfaceName: 'x3',
      );

      return await wireguard.stage();
    } catch (e) {
      print('Failed to get connection stage: $e');
      return VpnStage.disconnected;
    }
  }

  /// Deprecated: Use isConnected() instead which checks actual system state
  @deprecated
  Future<String> checkConnectionStatus() async {
    try {
      final wireguard = WireGuardFlutter.instance;
      await wireguard.initialize(
        interfaceName: 'x3',
      );

      final status = wireguard.stage();
      return status.toString();
    } catch (e) {
      print('Failed to get status: $e');
      return 'failed';
    }
  }
}
