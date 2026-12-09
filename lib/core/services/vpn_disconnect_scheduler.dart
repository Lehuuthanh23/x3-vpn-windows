import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:x3vpn/core/utils/app_platform.dart';

/// Schedules tunnel shutdown in native code so it still runs after the Flutter
/// process has been removed from memory.
class VpnDisconnectScheduler {
  VpnDisconnectScheduler._();

  static const _channel =
      MethodChannel('com.x3vpn.app/vpn_disconnect_scheduler');

  /// One-time Scheduled Task dừng tunnel đúng hạn kể cả khi app đã bị tắt.
  static const _taskName = 'X3VPN_AutoDisconnect';

  static Future<bool> schedule(DateTime disconnectAt) async {
    if (AppPlatform.isWindows) {
      return _scheduleWindowsTask(disconnectAt);
    }
    if (!AppPlatform.isMobile && !AppPlatform.isMacOS) return false;
    return await _channel.invokeMethod<bool>('scheduleDisconnect', {
          'disconnectAtEpochMs': disconnectAt.millisecondsSinceEpoch,
        }) ??
        false;
  }

  static Future<void> cancel() async {
    if (AppPlatform.isWindows) {
      await _deleteWindowsTask();
      return;
    }
    if (!AppPlatform.isMobile && !AppPlatform.isMacOS) return;
    await _channel.invokeMethod<void>('cancelDisconnect');
  }

  /// Tạo (hoặc ghi đè) task one-time chạy bằng `SYSTEM` để dừng + gỡ service
  /// WireGuard đúng giờ `disconnectAt`. Dùng PowerShell (chứ không phải
  /// `schtasks /ST`) để tránh phụ thuộc định dạng giờ theo region của máy.
  static Future<bool> _scheduleWindowsTask(DateTime disconnectAt) async {
    final command =
        _registerTaskCommand(disconnectAt.millisecondsSinceEpoch);
    try {
      final result = await Process.run(
        'powershell',
        ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', command],
      );
      if (result.exitCode != 0) {
        debugPrint(
          'Failed to schedule Windows auto disconnect (exit ${result.exitCode}): '
          '${result.stderr}',
        );
        return false;
      }
      return true;
    } catch (error) {
      debugPrint('Failed to schedule Windows auto disconnect: $error');
      return false;
    }
  }

  static Future<void> _deleteWindowsTask() async {
    try {
      await Process.run(
        'schtasks',
        ['/Delete', '/TN', _taskName, '/F'],
      );
    } catch (error) {
      debugPrint('Failed to delete Windows auto disconnect task: $error');
    }
  }

  /// PowerShell one-liner: trigger `-At` nhận epoch ms nên không lo format
  /// `HH:MM`/`MM/DD/YYYY` theo ngôn ngữ hệ thống.
  static String _registerTaskCommand(int disconnectAtEpochMs) {
    const action =
        "New-ScheduledTaskAction -Execute 'cmd.exe' "
        "-Argument '/c sc stop \"x3\" & sc delete \"x3\"'";
    const trigger =
        'New-ScheduledTaskTrigger -Once -At '
        '([DateTimeOffset]::FromUnixTimeMilliseconds(EPOCH_MS).LocalDateTime)';
    const register =
        "Register-ScheduledTask -TaskName 'X3VPN_AutoDisconnect' "
        '-Action \$a -Trigger \$t -User \'NT AUTHORITY\\SYSTEM\' -Force | Out-Null';
    return '\$a = $action; \$t = ${trigger.replaceAll('EPOCH_MS', '$disconnectAtEpochMs')}; $register';
  }
}
