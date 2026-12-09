import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:x3vpn/core/services/multi_stream_speed_test.dart';
import 'package:x3vpn/pages/speed_test/models/speed_test_result.dart';

class SpeedTestService {
  MultiStreamSpeedTest? _speedTest;
  bool _isRunning = false;
  int _generation = 0;
  double _lastProgressPercent = 0;

  bool get isRunning => _isRunning;

  Future<void> startSpeedTest({
    required void Function(
      double downloadSpeed,
      double uploadSpeed,
      double progressPercent,
    ) onProgress,
    required void Function(double? pingMs) onPing,
    required void Function(String phase) onPhase,
    required void Function(SpeedTestResult result) onComplete,
    required void Function(String error) onError,
  }) async {
    if (_isRunning) {
      onError('Speed test is already running');
      return;
    }

    _isRunning = true;
    _lastProgressPercent = 0;
    final generation = ++_generation;
    bool isCurrent() => _isRunning && generation == _generation;

    var downloadSpeed = 0.0;
    var uploadSpeed = 0.0;
    final speedTest = MultiStreamSpeedTest();
    _speedTest = speedTest;

    try {
      final result = await speedTest.start(
        onPing: (pingMs) {
          if (!isCurrent()) return;
          onPing(pingMs);
        },
        onProgress: (phase, percent, currentMbps) {
          if (!isCurrent()) return;

          switch (phase) {
            case MultiStreamTestPhase.ping:
              onPhase('Testing Ping...');
              return;
            case MultiStreamTestPhase.download:
              onPhase('Testing Download...');
              if (currentMbps > 0) downloadSpeed = currentMbps;
              _lastProgressPercent = percent.clamp(0, 100) * .5;
              break;
            case MultiStreamTestPhase.upload:
              onPhase('Testing Upload...');
              if (currentMbps > 0) uploadSpeed = currentMbps;
              _lastProgressPercent = 50 + (percent.clamp(0, 100) * .5);
              break;
          }

          onProgress(
            downloadSpeed,
            uploadSpeed,
            _lastProgressPercent,
          );
        },
      );

      if (!isCurrent()) return;
      _isRunning = false;
      _speedTest = null;
      _lastProgressPercent = 100;
      debugPrint(
        '[SpeedTest] Completed: '
        'ping=${result.pingMs.toStringAsFixed(1)}ms, '
        'download=${result.downloadMbps.toStringAsFixed(1)}Mbps '
        '(${result.downloadStreams} streams), '
        'upload=${result.uploadMbps.toStringAsFixed(1)}Mbps '
        '(${result.uploadStreams} streams)',
      );
      onComplete(
        SpeedTestResult(
          downloadSpeed: result.downloadMbps,
          uploadSpeed: result.uploadMbps,
          pingMs: result.pingMs,
          timestamp: DateTime.now(),
        ),
      );
    } on MultiStreamSpeedTestCancelled {
      if (generation == _generation) {
        _isRunning = false;
        _speedTest = null;
        onError('Speed test was cancelled');
      }
    } on Object catch (error) {
      if (!isCurrent()) return;
      _isRunning = false;
      _speedTest = null;
      onError('Speed test failed: $error');
    }
  }

  void cancelSpeedTest({String reason = 'unspecified'}) {
    final wasRunning = _isRunning;
    ++_generation;
    _isRunning = false;
    if (wasRunning) {
      debugPrint(
        '[SpeedTest] Stopping multi-stream test: reason=$reason, '
        'progress=${_lastProgressPercent.toStringAsFixed(1)}%',
      );
      _speedTest?.cancel();
    }
    _speedTest = null;
  }

  void dispose() => cancelSpeedTest(reason: 'service_disposed');
}

class SpeedTestLogic extends GetxController {
  final SpeedTestService speedTestService = SpeedTestService();

  bool isTestRunning = false;
  bool isTestCompleted = false;
  double currentSpeed = 0;
  double downloadSpeed = 0;
  double uploadSpeed = 0;
  double pingMs = 0;
  double progressPercent = 0;
  String testPhase = 'Ready';
  String errorMessage = '';
  bool hasError = false;
  final List<SpeedTestResult> testHistory = [];

  Future<void> startSpeedTest({
    required VoidCallback onStarted,
    required void Function(bool failed) onFinished,
  }) async {
    if (speedTestService.isRunning) return;

    isTestRunning = true;
    isTestCompleted = false;
    hasError = false;
    errorMessage = '';
    currentSpeed = 0;
    downloadSpeed = 0;
    uploadSpeed = 0;
    pingMs = 0;
    progressPercent = 0;
    testPhase = 'Testing Ping...';
    update();
    onStarted();

    await speedTestService.startSpeedTest(
      onPhase: (phase) {
        testPhase = phase;
        update();
      },
      onPing: (value) {
        pingMs = value ?? 0;
        update();
      },
      onProgress: (download, upload, progress) {
        downloadSpeed = download;
        uploadSpeed = upload;
        progressPercent = progress.clamp(0.0, 100.0);
        currentSpeed = testPhase == 'Testing Upload...' ? upload : download;
        update();
      },
      onComplete: (result) {
        isTestRunning = false;
        isTestCompleted = true;
        testPhase = 'Completed';
        downloadSpeed = result.downloadSpeed;
        uploadSpeed = result.uploadSpeed;
        pingMs = result.pingMs;
        progressPercent = 100;
        testHistory.insert(0, result);
        if (testHistory.length > 10) testHistory.removeLast();
        _finishWithError('', onFinished);
      },
      onError: (error) => _finishWithError(error, onFinished),
    );
  }

  void retry({
    required VoidCallback onStarted,
    required void Function(bool failed) onFinished,
  }) {
    hasError = false;
    errorMessage = '';
    update();
    startSpeedTest(onStarted: onStarted, onFinished: onFinished);
  }

  void cancelSpeedTest({
    bool notify = true,
    String reason = 'unspecified',
  }) {
    speedTestService.cancelSpeedTest(reason: reason);
    isTestRunning = false;
    testPhase = 'Ready';
    progressPercent = 0;
    if (notify) update();
  }

  void _finishWithError(
    String error,
    void Function(bool failed) onFinished,
  ) {
    var friendlyMessage = error;
    final normalized = error.toLowerCase();
    if (normalized.contains('socket') ||
        normalized.contains('network') ||
        normalized.contains('connection') ||
        normalized.contains('timeout')) {
      friendlyMessage = 'No internet connection detected';
    }

    isTestRunning = false;
    hasError = error.isNotEmpty;
    errorMessage = friendlyMessage;
    if (error.isNotEmpty) progressPercent = 0;
    testPhase = error.isNotEmpty
        ? 'Error'
        : isTestCompleted
            ? 'Completed'
            : 'Ready';
    update();
    onFinished(error.isNotEmpty);
  }

  @override
  void onClose() {
    speedTestService.dispose();
    super.onClose();
  }
}
