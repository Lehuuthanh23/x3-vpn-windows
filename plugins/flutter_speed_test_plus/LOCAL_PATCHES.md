# Local patches

This directory vendors `flutter_speed_test_plus` 1.0.10.

The iOS implementation has two local fixes in
`ios/Classes/SwiftFlutterSpeedTestPlusPlugin.swift`:

- Upload tests use the `fileSize` received from Dart instead of a hard-coded
  60 MB payload.
- The native URLSession timeout is 90 seconds instead of 20,000 seconds.

The package also exports `MultiStreamSpeedTest`, a privacy-friendly Dart
engine used by X3VPN. It measures median HTTP latency, performs an adaptive
warm-up, selects 2/4/6 parallel connections, and runs duration-based download
and upload tests against Cloudflare's dedicated speed-test endpoints. It does
not request or transmit device location.

Keep these changes when upgrading or replacing the upstream package.
