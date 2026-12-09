import 'package:flutter/material.dart';
import 'dart:math' as math;

class ServerConfig {
  static const List<int> _serverCountPattern = [3, 5, 7, 4, 6];

  /// Get number of servers for a specific location using repeating algorithm
  static int getServerCount(String locationCode) {
    // Convert location code to index for consistent results
    final locationHash = locationCode.hashCode.abs();
    final patternIndex = locationHash % _serverCountPattern.length;
    return _serverCountPattern[patternIndex];
  }

  /// Get server list for a specific location
  static List<ServerInfo> getServersForLocation(
      String locationCode, String locationName) {
    final serverCount = getServerCount(locationCode);
    final servers = <ServerInfo>[];

    for (int i = 1; i <= serverCount; i++) {
      servers.add(ServerInfo(
        id: '${locationCode}_server_$i',
        name: '$locationName Server #$i',
        locationCode: locationCode,
        locationName: locationName,
        ping: _generatePing(locationCode, i),
        load: _generateLoad(locationCode, i),
        isOnline: true,
      ));
    }

    return servers;
  }

  static int _generatePing(String locationCode, int serverIndex) {
    final locationHash = locationCode.hashCode.abs();
    final basePing = 20 + (locationHash % 80); // 20-100ms base
    final variance = (serverIndex * 7) % 20; // Server-specific variance
    return basePing + variance;
  }

  /// Generate realistic server load percentage
  static int _generateLoad(String locationCode, int serverIndex) {
    final now = DateTime.now();
    final secondsInDay = 24 * 60 * 60;
    final tSeconds = now.hour * 3600 + now.minute * 60 + now.second;
    final t = (tSeconds / secondsInDay) * 2 * math.pi; // 0..2π

    final locationHash = locationCode.hashCode.abs();
    final serverCount = getServerCount(locationCode);

    // Number of hot servers: 1 or 2 per location (deterministic).
    final int hotCount = (locationHash % 2) + 1; // 1..2

    // Deterministically choose hot indices from location only.
    final int hot1 = (locationHash % serverCount) + 1; // 1..serverCount
    int? hot2;
    if (hotCount == 2 && serverCount > 1) {
      hot2 = ((locationHash ~/ 7) % serverCount) + 1;
      if (hot2 == hot1) {
        hot2 = (hot1 % serverCount) + 1; // next one, wrap if needed
      }
    }
    final bool isHot =
        serverIndex == hot1 || (hot2 != null && serverIndex == hot2);

    // Diurnal variation peaking ~21:00 local time -> 0..1
    final double tPeak = (21 / 24) * 2 * math.pi;
    final double diurnal01 = 0.5 + 0.5 * math.sin(t - (tPeak - math.pi / 2));

    // Slight position-based spread (not random, not seeded by id)
    final double pos =
        serverCount > 1 ? (serverIndex - 1) / (serverCount - 1) : 0.0; // 0..1
    final double posWave =
        0.5 * (1 + math.sin((pos - 0.5) * math.pi)); // 0..1, peak middle

    // Ranges
    const int lowMin = 11, lowMax = 25; // inclusive range
    const int hotMin = 41, hotMax = 75; // inclusive range (>40)

    // Centers with diurnal shift
    final double lowCenter =
        lowMin + (lowMax - lowMin) * (0.4 + 0.2 * diurnal01);
    final double hotCenter =
        hotMin + (hotMax - hotMin) * (0.45 + 0.25 * diurnal01);

    // Apply small spread by position
    final double lowVal =
        (lowCenter + (lowMax - lowMin) * 0.15 * (posWave - 0.5))
            .clamp(lowMin.toDouble(), lowMax.toDouble());
    final double hotVal =
        (hotCenter + (hotMax - hotMin) * 0.2 * (posWave - 0.5))
            .clamp(hotMin.toDouble(), hotMax.toDouble());

    // Minor location-time jitter shared across servers (keeps ordering stable)
    final double jitter = 0.5 *
        math.sin(
          (now.minute / 60.0) * 2 * math.pi +
              (locationHash % 360) * math.pi / 180.0,
        );

    final double val = (isHot ? hotVal : lowVal) + jitter;
    final double clamped = (isHot
        ? val.clamp(hotMin.toDouble(), hotMax.toDouble())
        : val.clamp(lowMin.toDouble(), lowMax.toDouble()));

    return clamped.round();
  }
}

/// Server information model
class ServerInfo {
  final String id;
  final String name;
  final String locationCode;
  final String locationName;
  final int ping;
  final int load;
  final bool isOnline;

  const ServerInfo({
    required this.id,
    required this.name,
    required this.locationCode,
    required this.locationName,
    required this.ping,
    required this.load,
    required this.isOnline,
  });

  /// Get load status color
  Color get loadColor {
    if (load < 40) return const Color(0xFF2ECC71); // Green
    if (load < 70) return const Color(0xFFF39C12); // Orange
    return const Color(0xFFE74C3C); // Red
  }

  /// Get load status text
  String get loadStatus {
    if (load < 40) return 'Low';
    if (load < 70) return 'Medium';
    return 'High';
  }
}
