import 'dart:async';
import 'dart:io';

class PingService {
  static const int _timeoutMs = 3000;
  static const int _maxConcurrentPings = 5;

  /// Ping a single IP address and return latency in milliseconds
  static Future<int?> pingHost(String host) async {
    try {
      final stopwatch = Stopwatch()..start();

      final socket = await Socket.connect(
        host,
        1500, // Standard HTTP port
        timeout: const Duration(milliseconds: _timeoutMs),
      );

      stopwatch.stop();
      await socket.close();

      return stopwatch.elapsedMilliseconds;
    } catch (e) {
      print('❌ [PingService] Failed to ping $host: $e');
      return null;
    }
  }

  /// Ping multiple hosts with performance optimization
  static Future<Map<String, int?>> pingMultipleHosts(List<String> hosts) async {
    final results = <String, int?>{};

    // Process hosts in batches to avoid overwhelming the system
    for (int i = 0; i < hosts.length; i += _maxConcurrentPings) {
      final batch = hosts.skip(i).take(_maxConcurrentPings).toList();

      final futures = batch.map((host) async {
        final ping = await pingHost(host);
        return MapEntry(host, ping);
      });

      final batchResults = await Future.wait(futures);
      for (final entry in batchResults) {
        results[entry.key] = entry.value;
      }

      // Small delay between batches to prevent network congestion
      if (i + _maxConcurrentPings < hosts.length) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }

    return results;
  }

  /// Generate mock load percentage (since BE doesn't provide this yet)
  static int generateMockLoad() {
    return 20 + (DateTime.now().millisecondsSinceEpoch % 60);
  }
}
