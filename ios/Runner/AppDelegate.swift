import Flutter
import NetworkExtension
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "com.x3vpn.app/vpn_disconnect_scheduler",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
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
        self.scheduleVpnDisconnect(deadline.int64Value, result: result)
      case "cancelDisconnect":
        self.cancelVpnDisconnect(result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private let vpnAppGroup = "group.com.x3app.x3vpn"
  private let disconnectDeadlineKey = "vpn_disconnect_deadline_epoch_ms"

  private func scheduleVpnDisconnect(_ deadline: Int64, result: @escaping FlutterResult) {
    UserDefaults(suiteName: vpnAppGroup)?.set(deadline, forKey: disconnectDeadlineKey)
    sendTunnelCommand(
      ["command": "scheduleDisconnect", "disconnectAtEpochMs": deadline],
      result: result
    )
  }

  private func cancelVpnDisconnect(result: @escaping FlutterResult) {
    UserDefaults(suiteName: vpnAppGroup)?.removeObject(forKey: disconnectDeadlineKey)
    sendTunnelCommand(["command": "cancelDisconnect"], result: result)
  }

  private func sendTunnelCommand(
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
        // The deadline remains in App Group storage and will be picked up by
        // PacketTunnelProvider the next time the tunnel starts.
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
