import 'dart:async';
import 'dart:math';

import 'package:get/get.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/data/controllers/ip_check_controller.dart';

class IpCheckLogic extends GetxController {
  IpCheckLogic(this._controller);

  final IpCheckController _controller;
  String? ip;
  bool isLoading = true;
  String? error;
  int currentCheckStep = 0;
  List<String> checkSteps = [];
  bool _requestRunning = false;

  void setCheckSteps(AppLocalizations l10n) {
    checkSteps = [
      l10n.initializingSec,
      l10n.sendingRequest,
      l10n.checkingYourIP,
      l10n.checkingYourInternet,
      l10n.completed,
    ];
    update();
  }

  Future<void> refreshIp({required String cannotConnectMessage}) async {
    if (isClosed || _requestRunning || checkSteps.isEmpty) return;
    _requestRunning = true;
    isLoading = true;
    error = null;
    ip = null;
    currentCheckStep = 0;
    update();

    try {
      for (var index = 0; index < checkSteps.length; index++) {
        if (isClosed) return;
        currentCheckStep = index;
        update();

        if (index == 2) await _fetchIp(cannotConnectMessage);
        if (isClosed) return;

        final delay =
            index == checkSteps.length - 1 ? 1000 : 400 + Random().nextInt(400);
        await Future<void>.delayed(Duration(milliseconds: delay));
      }

      if (isClosed) return;
      currentCheckStep = checkSteps.length;
      update();
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    } finally {
      isLoading = false;
      _requestRunning = false;
      if (!isClosed) update();
    }
  }

  Future<void> _fetchIp(String cannotConnectMessage) async {
    try {
      ip = await _controller.fetchPublicIp();
      error = null;
    } on TimeoutException {
      error = cannotConnectMessage;
    } catch (_) {
      error = cannotConnectMessage;
    }
    if (!isClosed) update();
  }
}
