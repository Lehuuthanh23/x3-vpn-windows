import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:x3vpn/core/storage/app_secure_storage.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:cryptography/cryptography.dart';

class DeviceService {
  static final DeviceService _instance = DeviceService._internal();

  factory DeviceService() {
    return _instance;
  }

  DeviceService._internal();

  final String _fingerprintKey = 'device_fingerprint';
  final String _currentDeviceIdKey = 'current_device_id';
  final String _currentSubscriptionIdKey = 'current_subscription_id';
  final String _currentIdPlanKey = 'current_id_plan';
  final String _privateKeyKey = 'private_wg_key';

  /// Lấy ID subscription hiện tại
  Future<String?> getCurrentSubscriptionId() async {
    final subscriptionId =
        await AppSecureStorage.read(_currentSubscriptionIdKey);
    debugPrint('Retrieved current subscription ID: $subscriptionId');
    return subscriptionId;
  }

  /// Lưu ID subscription hiện tại
  Future<void> saveCurrentSubscriptionId(String subscriptionId) async {
    await AppSecureStorage.write(_currentSubscriptionIdKey, subscriptionId);
    debugPrint('Saved current subscription ID: $subscriptionId');
  }

  /// Xóa ID subscription hiện tại
  Future<void> clearCurrentSubscriptionId() async {
    await AppSecureStorage.delete(_currentSubscriptionIdKey);
    debugPrint('Cleared current subscription ID');
  }

  /// Lấy ID plan hiện tại
  Future<String?> getCurrentIdPlan() async {
    final idPlan = await AppSecureStorage.read(_currentIdPlanKey);
    debugPrint('Retrieved current id plan: $idPlan');
    return idPlan;
  }

  /// Lưu ID plan hiện tại
  Future<void> saveCurrentIdPlan(String idPlan) async {
    await AppSecureStorage.write(_currentIdPlanKey, idPlan);
    debugPrint('Saved current id plan: $idPlan');
  }

  /// Xóa ID plan hiện tại
  Future<void> clearCurrentIdPlan() async {
    await AppSecureStorage.delete(_currentIdPlanKey);
    debugPrint('Cleared current id plan');
  }

  /// Lấy hoặc tạo device fingerprint sử dụng WireGuard public key
  Future<String> getDeviceFingerprint() async {
    // Kiểm tra xem đã có fingerprint chưa
    String? fingerprint = await AppSecureStorage.read(_fingerprintKey);

    // Nếu chưa có, tạo mới và lưu vào secure storage
    if (fingerprint == null) {
      final algorithm = X25519();
      final keyPair = await algorithm.newKeyPair();
      final publicKey = await keyPair.extractPublicKey();
      final privateKey = await keyPair.extractPublicKey();
      final privateBytes = privateKey.bytes;
      final publicKeyBytes = publicKey.bytes;

      // Encode public key thành base64 (format chuẩn của WireGuard)
      fingerprint = base64Encode(publicKeyBytes);
      final privateString = base64Encode(privateBytes);

      await AppSecureStorage.write(_fingerprintKey, fingerprint);
      await AppSecureStorage.write(_privateKeyKey, privateString);
      debugPrint('Created new WireGuard device fingerprint: $fingerprint');
      debugPrint('Created new WireGuard device private key: $privateString');
    } else {
      debugPrint('Found existing WireGuard device fingerprint: $fingerprint');
    }

    return fingerprint;
  }

  /// Xóa Wireguard fingerprint
  Future<void> clearDeviceFingerprint() async {
    await AppSecureStorage.delete(_fingerprintKey);
  }

  /// Lấy tên thiết bị (hỗ trợ cả iOS và Android)
  Future<String> getDeviceName() async {
    try {
      // Sử dụng tên mặc định nếu gặp lỗi MissingPluginException
      final deviceInfo = DeviceInfoPlugin();

      if (defaultTargetPlatform == TargetPlatform.android) {
        try {
          // Android
          final androidInfo = await deviceInfo.androidInfo;
          return '${androidInfo.brand} ${androidInfo.model}';
        } catch (e) {
          debugPrint('Error getting Android device info: $e');
          return 'Android Device';
        }
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        try {
          // iOS
          final iosInfo = await deviceInfo.iosInfo;
          return '${iosInfo.name} ${iosInfo.model}';
        } catch (e) {
          debugPrint('Error getting iOS device info: $e');
          return 'iOS Device';
        }
      } else if (defaultTargetPlatform == TargetPlatform.windows) {
        try {
          // Windows: máy tính cá nhân, hiển thị tên máy trong danh sách thiết bị
          // của gói (ví dụ "DESKTOP-ABC123 (Windows)").
          final windowsInfo = await deviceInfo.windowsInfo;
          final name = windowsInfo.computerName.trim();
          return name.isNotEmpty ? '$name (Windows)' : 'Windows PC';
        } catch (e) {
          debugPrint('Error getting Windows device info: $e');
          return 'Windows PC';
        }
      } else if (defaultTargetPlatform == TargetPlatform.macOS) {
        try {
          // macOS: tương tự Windows, hiển thị tên máy (ví dụ "MacBook-Pro (macOS)").
          final macInfo = await deviceInfo.macOsInfo;
          final name = macInfo.computerName.trim();
          return name.isNotEmpty ? '$name (macOS)' : 'Mac';
        } catch (e) {
          debugPrint('Error getting macOS device info: $e');
          return 'Mac';
        }
      } else {
        // Các nền tảng khác
        return 'X3VPN Device';
      }
    } catch (e) {
      debugPrint('Error getting device name: $e');
      return 'X3VPN Device';
    }
  }

  /// Lưu ID Device hiện tại
  Future<void> saveCurrentDeviceId(String idDevice) async {
    await AppSecureStorage.write(_currentDeviceIdKey, idDevice);
    debugPrint('Saved current device ID: $idDevice');
  }

  /// Lấy ID Device hiện tại
  Future<String?> getCurrentDeviceId() async {
    final idDevice = await AppSecureStorage.read(_currentDeviceIdKey);
    debugPrint('Retrieved current device ID: $idDevice');
    return idDevice;
  }

  /// Xóa ID thiết bị hiện tại (khi logout)
  Future<void> clearCurrentDeviceId() async {
    await AppSecureStorage.delete(_currentDeviceIdKey);
    debugPrint('Cleared current device ID');
  }
}
