class SpeedTestResult {
  const SpeedTestResult({
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.pingMs,
    required this.timestamp,
  });

  final double downloadSpeed;
  final double uploadSpeed;
  final double pingMs;
  final DateTime timestamp;
}
