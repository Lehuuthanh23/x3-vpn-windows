import Cocoa
import FlutterMacOS
import NetworkExtension

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    VpnDisconnectScheduler.register(messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}

/// Tương đương VpnDisconnectScheduler trong `ios/Runner/AppDelegate.swift`.
/// App gửi deadline tới tunnel provider (chạy tiến trình riêng) + ghi vào
/// App Group storage để provider tự ngắt đúng hạn kể cả khi app đã đóng.
enum VpnDisconnectScheduler {
  private static let channelName = "com.x3vpn.app/vpn_disconnect_scheduler"
  private static let vpnAppGroup = "group.com.x3app.x3vpn"
  private static let disconnectDeadlineKey = "vpn_disconnect_deadline_epoch_ms"

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "scheduleDisconnect":
        guard
          let arguments = call.arguments as? [String: Any],
          let deadline = arguments["disconnectAtEpochMs"] as? NSNumber
        else {
          result(FlutterError(
            code: "invalid_deadline",
            message: "Missing disconnect deadline",
            details: nil
          ))
          return
        }
        UserDefaults(suiteName: vpnAppGroup)?.set(deadline, forKey: disconnectDeadlineKey)
        sendTunnelCommand(
          ["command": "scheduleDisconnect", "disconnectAtEpochMs": deadline],
          result: result
        )
      case "cancelDisconnect":
        UserDefaults(suiteName: vpnAppGroup)?.removeObject(forKey: disconnectDeadlineKey)
        sendTunnelCommand(["command": "cancelDisconnect"], result: result)
      default:
        result(nil)
      }
    }
  }

  private static func sendTunnelCommand(
    _ command: [String: Any],
    result: @escaping FlutterResult
  ) {
    guard let data = try? JSONSerialization.data(withJSONObject: command) else {
      result(false)
      return
    }

    NETunnelProviderManager.loadAllFromPreferences { managers, error in
      guard
        error == nil,
        let session = managers?.first?.connection as? NETunnelProviderSession,
        session.status != .disconnected,
        session.status != .invalid
      else {
        // Deadline vẫn còn trong App Group storage; provider sẽ tự nhặt
        // khi tunnel khởi động lại.
        result(error == nil)
        return
      }

      do {
        try session.sendProviderMessage(data) { _ in result(true) }
      } catch {
        result(FlutterError(
          code: "provider_message_failed",
          message: error.localizedDescription,
          details: nil
        ))
      }
    }
  }
}
