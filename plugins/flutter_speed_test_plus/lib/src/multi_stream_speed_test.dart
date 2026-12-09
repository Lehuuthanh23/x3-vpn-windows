import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

enum MultiStreamTestPhase { ping, download, upload }

class MultiStreamSpeedTestResult {
  const MultiStreamSpeedTestResult({
    required this.downloadMbps,
    required this.uploadMbps,
    required this.pingMs,
    required this.downloadStreams,
    required this.uploadStreams,
  });

  final double downloadMbps;
  final double uploadMbps;
  final double pingMs;
  final int downloadStreams;
  final int uploadStreams;
}

typedef MultiStreamProgressCallback = void Function(
  MultiStreamTestPhase phase,
  double percent,
  double currentMbps,
);

class MultiStreamSpeedTest {
  MultiStreamSpeedTest({
    this.downloadUrl = 'https://speed.cloudflare.com/__down',
    this.uploadUrl = 'https://speed.cloudflare.com/__up',
    this.testDuration = const Duration(seconds: 10),
  });

  final String downloadUrl;
  final String uploadUrl;
  final Duration testDuration;

  HttpClient? _client;
  bool _cancelled = false;
  bool _running = false;

  bool get isRunning => _running;

  Future<MultiStreamSpeedTestResult> start({
    required MultiStreamProgressCallback onProgress,
    required void Function(double pingMs) onPing,
  }) async {
    if (_running) throw StateError('A speed test is already running');
    _running = true;
    _cancelled = false;

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 5)
      ..idleTimeout = const Duration(seconds: 5)
      ..maxConnectionsPerHost = 10
      ..userAgent = 'X3VPN-SpeedTest/1.0';
    _client = client;

    try {
      onProgress(MultiStreamTestPhase.ping, 0, 0);
      final pingMs = await _measurePing(client);
      _throwIfCancelled();
      onPing(pingMs);
      onProgress(MultiStreamTestPhase.ping, 100, 0);

      // Keep the workload identical between runs. A short single-stream
      // warm-up is too sensitive to transient latency and previously made a
      // retry use much smaller requests than the first test.
      const downloadStreams = 8;
      const downloadChunkBytes = 8 * 1024 * 1024;

      final downloadMbps = await _measureDownload(
        client,
        streams: downloadStreams,
        chunkBytes: downloadChunkBytes,
        onProgress: onProgress,
      );
      _throwIfCancelled();

      const uploadStreams = 4;
      const uploadChunkBytes = 1024 * 1024;
      final uploadMbps = await _measureUpload(
        client,
        streams: uploadStreams,
        chunkBytes: uploadChunkBytes,
        onProgress: onProgress,
      );
      _throwIfCancelled();

      return MultiStreamSpeedTestResult(
        downloadMbps: downloadMbps,
        uploadMbps: uploadMbps,
        pingMs: pingMs,
        downloadStreams: downloadStreams,
        uploadStreams: uploadStreams,
      );
    } finally {
      _running = false;
      _client = null;
      client.close(force: true);
    }
  }

  Future<double> _measurePing(HttpClient client) async {
    final samples = <double>[];
    var warmupCompleted = false;

    for (var attempt = 0; attempt < 8 && samples.length < 5; attempt++) {
      _throwIfCancelled();
      final stopwatch = Stopwatch()..start();
      try {
        final uri = Uri.parse(
          '$downloadUrl?bytes=0&t=${DateTime.now().microsecondsSinceEpoch}',
        );
        final request = await client.getUrl(uri).timeout(
              const Duration(seconds: 3),
            );
        request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
        final response = await request.close().timeout(
              const Duration(seconds: 3),
            );
        await response.drain<void>().timeout(const Duration(seconds: 3));
        stopwatch.stop();
        if (response.statusCode < 200 || response.statusCode >= 300) continue;
        if (!warmupCompleted) {
          warmupCompleted = true;
          continue;
        }
        samples.add(stopwatch.elapsedMicroseconds / 1000);
      } on TimeoutException {
        stopwatch.stop();
      } on SocketException {
        stopwatch.stop();
      }
    }

    if (samples.isEmpty) throw const SocketException('Could not measure ping');
    samples.sort();
    final middle = samples.length ~/ 2;
    return samples.length.isOdd
        ? samples[middle]
        : (samples[middle - 1] + samples[middle]) / 2;
  }

  Future<double> _measureDownload(
    HttpClient client, {
    required int streams,
    required int chunkBytes,
    required MultiStreamProgressCallback onProgress,
  }) async {
    var transferredBytes = 0;
    final speedSamples = <double>[];
    final snapshots = <_TransferSnapshot>[];
    final stopwatch = Stopwatch()..start();
    final deadline = DateTime.now().add(testDuration);
    final progressTimer =
        Timer.periodic(const Duration(milliseconds: 250), (_) {
      final progress =
          stopwatch.elapsedMilliseconds / testDuration.inMilliseconds * 100;
      final currentSpeed = _recordSpeedSample(
        snapshots,
        speedSamples,
        stopwatch.elapsedMicroseconds,
        transferredBytes,
      );
      onProgress(
        MultiStreamTestPhase.download,
        progress.clamp(0, 99),
        currentSpeed,
      );
    });

    try {
      await Future.wait(
        List.generate(streams, (_) async {
          while (!_cancelled && DateTime.now().isBefore(deadline)) {
            try {
              await _downloadOnce(
                client,
                chunkBytes,
                (count) => transferredBytes += count,
              );
            } on TimeoutException {
              await Future<void>.delayed(const Duration(milliseconds: 80));
            } on SocketException {
              await Future<void>.delayed(const Duration(milliseconds: 80));
            }
          }
        }),
      );
    } finally {
      progressTimer.cancel();
      stopwatch.stop();
    }

    if (transferredBytes == 0) {
      throw const SocketException('Download test transferred no data');
    }
    final speed = _stableSpeed(
      speedSamples,
      fallback: _toMbps(transferredBytes, stopwatch.elapsed),
    );
    onProgress(MultiStreamTestPhase.download, 100, speed);
    return speed;
  }

  Future<void> _downloadOnce(
    HttpClient client,
    int bytes,
    void Function(int bytes) onBytes,
  ) async {
    _throwIfCancelled();
    final uri = Uri.parse(
      '$downloadUrl?bytes=$bytes&t=${DateTime.now().microsecondsSinceEpoch}',
    );
    final request = await client.getUrl(uri).timeout(
          const Duration(seconds: 5),
        );
    request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
    final response = await request.close().timeout(const Duration(seconds: 5));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('Download returned HTTP ${response.statusCode}');
    }
    await for (final chunk in response.timeout(const Duration(seconds: 5))) {
      _throwIfCancelled();
      onBytes(chunk.length);
    }
  }

  Future<double> _measureUpload(
    HttpClient client, {
    required int streams,
    required int chunkBytes,
    required MultiStreamProgressCallback onProgress,
  }) async {
    final payload = Uint8List(chunkBytes);
    var transferredBytes = 0;
    final speedSamples = <double>[];
    final snapshots = <_TransferSnapshot>[];
    final stopwatch = Stopwatch()..start();
    final deadline = DateTime.now().add(testDuration);
    final progressTimer =
        Timer.periodic(const Duration(milliseconds: 250), (_) {
      final progress =
          stopwatch.elapsedMilliseconds / testDuration.inMilliseconds * 100;
      final currentSpeed = _recordSpeedSample(
        snapshots,
        speedSamples,
        stopwatch.elapsedMicroseconds,
        transferredBytes,
      );
      onProgress(
        MultiStreamTestPhase.upload,
        progress.clamp(0, 99),
        currentSpeed,
      );
    });

    try {
      await Future.wait(
        List.generate(streams, (_) async {
          while (!_cancelled && DateTime.now().isBefore(deadline)) {
            try {
              await _uploadOnce(
                client,
                payload,
                (count) => transferredBytes += count,
              );
            } on TimeoutException {
              await Future<void>.delayed(const Duration(milliseconds: 80));
            } on SocketException {
              await Future<void>.delayed(const Duration(milliseconds: 80));
            }
          }
        }),
      );
    } finally {
      progressTimer.cancel();
      stopwatch.stop();
    }

    if (transferredBytes == 0) {
      throw const SocketException('Upload test transferred no data');
    }
    final speed = _stableSpeed(
      speedSamples,
      fallback: _toMbps(transferredBytes, stopwatch.elapsed),
    );
    onProgress(MultiStreamTestPhase.upload, 100, speed);
    return speed;
  }

  Future<void> _uploadOnce(
    HttpClient client,
    Uint8List payload,
    void Function(int bytes) onBytes,
  ) async {
    _throwIfCancelled();
    final request = await client.postUrl(Uri.parse(uploadUrl)).timeout(
          const Duration(seconds: 5),
        );
    request.contentLength = payload.length;
    request.headers.contentType = ContentType.binary;
    request.add(payload);
    await request.flush().timeout(const Duration(seconds: 5));
    // Count the payload as soon as it has been flushed to the socket. Waiting
    // for the response makes the upload gauge stay empty at phase startup.
    onBytes(payload.length);
    final response = await request.close().timeout(const Duration(seconds: 8));
    await response.drain<void>().timeout(const Duration(seconds: 5));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('Upload returned HTTP ${response.statusCode}');
    }
  }

  double _recordSpeedSample(
    List<_TransferSnapshot> snapshots,
    List<double> samples,
    int elapsedMicroseconds,
    int transferredBytes,
  ) {
    snapshots.add(_TransferSnapshot(elapsedMicroseconds, transferredBytes));
    while (snapshots.length > 2 &&
        elapsedMicroseconds - snapshots.first.microseconds > 1500000) {
      snapshots.removeAt(0);
    }

    final speed = _windowSpeed(snapshots);
    if (speed <= 0) return 0;

    // Show the preliminary window on the live gauge. Keep ramp-up samples out
    // of [samples] so they cannot skew the stable final result.
    if (elapsedMicroseconds < 1500000) return speed;

    samples.add(speed);
    final recentStart = math.max(0, samples.length - 7);
    return _median(samples.sublist(recentStart));
  }

  double _windowSpeed(List<_TransferSnapshot> snapshots) {
    if (snapshots.length < 2) return 0;
    final first = snapshots.first;
    final last = snapshots.last;
    final elapsed = math.max(1, last.microseconds - first.microseconds);
    final bytes = math.max(0, last.bytes - first.bytes);
    return bytes * 8 / elapsed;
  }

  double _stableSpeed(List<double> samples, {required double fallback}) {
    if (samples.isEmpty) return fallback;
    return _median(samples);
  }

  double _median(List<double> samples) {
    final sorted = List<double>.of(samples)..sort();
    final middle = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[middle]
        : (sorted[middle - 1] + sorted[middle]) / 2;
  }

  double _toMbps(int bytes, Duration elapsed) {
    final micros = math.max(1, elapsed.inMicroseconds);
    return bytes * 8 / micros;
  }

  void _throwIfCancelled() {
    if (_cancelled) throw const MultiStreamSpeedTestCancelled();
  }

  void cancel() {
    if (!_running) return;
    _cancelled = true;
    _client?.close(force: true);
  }
}

class _TransferSnapshot {
  const _TransferSnapshot(this.microseconds, this.bytes);

  final int microseconds;
  final int bytes;
}

class MultiStreamSpeedTestCancelled implements Exception {
  const MultiStreamSpeedTestCancelled();

  @override
  String toString() => 'Speed test cancelled';
}
