part of '../vpn_view.dart';

class _ConnectButton extends StatelessWidget {
  final AnimationController controller;
  const _ConnectButton({required this.controller});

  // Check if this is the first time connecting to VPN on iOS
  static Future<bool> _isFirstTimeIOSConnection() async {
    try {
      final hasConnectedBefore =
          AppSP.get<bool>(AppSPKey.hasConnectedVpnBefore) ?? false;
      return !hasConnectedBefore;
    } catch (e) {
      print('Error checking first time connection: $e');
      return false;
    }
  }

  // Show iOS first-time connection dialog with passcode instruction
  static Future<void> _showIOSFirstTimeDialog(BuildContext context) async {
    return CustomDialog.show<void>(
      context: context,
      barrierDismissible: false,
      icon: Icons.security_rounded,
      type: CustomDialogType.warning,
      title: AppLocalizations.of(context).iosDialogTitle,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).iosDialogDescription),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).iosDialogNextSteps,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(AppLocalizations.of(context).iosDialogSteps),
        ],
      ),
      secondaryText: AppLocalizations.of(context).iosDialogCancel,
      primaryText: AppLocalizations.of(context).iosDialogContinue,
      onPrimary: (dialogContext) async {
        Navigator.of(dialogContext).pop();
        await AppSP.set(AppSPKey.hasConnectedVpnBefore, true);
        if (!context.mounted) return;
        await _runVpnOperation(
          context,
          message: AppLocalizations.of(context).connectingToServer,
          operation: Get.find<VpnLogic>().connect,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return _VpnLogicBuilder(
      builder: (context, state) {
        final isConnected = state.status.isConnected;
        final l10n = AppLocalizations.of(context);

        const premiumGold = ModernColors.surfaceBadgeEnd;

        if (isConnected) {
          return buildConnectedLocationCard(
            context,
            l10n,
            state,
            premiumGold,
          );
        }

        final buttonSize = context.responsiveSize(
          defaultSize: 220,
          seSize: 176,
          plusSize: 186,
          standardSize: 196,
          largeSize: 208,
          proSize: 202,
          proMaxSize: 220,
        );

        return GestureDetector(
          onTap: () async {
            if (state.status.isConnected) {
              await _runVpnOperation(
                context,
                message: l10n.loadingDialogMessage,
                operation: state.disconnect,
              );
            } else if (state.status.isDisconnected) {
              if (Platform.isIOS && await _isFirstTimeIOSConnection()) {
                await _showIOSFirstTimeDialog(context);
              } else {
                await _runVpnOperation(
                  context,
                  message: l10n.connectingToServer,
                  operation: state.connect,
                );
              }
            }
          },
          child: _PowerConnectButtonFace(
            label: l10n.connect,
            size: buttonSize,
          ),
        );
      },
    );
  }

  static Widget buildConnectedLocationCard(
    BuildContext context,
    AppLocalizations l10n,
    VpnLogic state,
    Color premiumGold,
  ) {
    final location = state.selectedLocation;
    final normalizedIso2 = location.iso2.trim().toLowerCase();
    final countryGeometry = _mapGeometryForCountry(location.iso2);
    final colors = context.appColors;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final virtualIp = state.publicIp;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colors.cardLight, colors.card],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: premiumGold.withValues(alpha: isDark ? .55 : .72),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: premiumGold.withValues(alpha: isDark ? .18 : .12),
                blurRadius: 28,
                spreadRadius: 2,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(23)),
                child: SizedBox(
                  height: context.responsiveSize(
                    defaultSize: 190,
                    seSize: 150,
                    plusSize: 160,
                    standardSize: 170,
                    largeSize: 182,
                    proSize: 176,
                    proMaxSize: 190,
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(
                        color: colors.pageMiddle,
                        child: countryGeometry == null
                            ? Center(
                                child: Icon(
                                  Icons.public,
                                  size: 88,
                                  color: colors.textTertiary,
                                ),
                              )
                            : _InteractiveCountryMap(
                                key: ValueKey(normalizedIso2),
                                iso2: normalizedIso2,
                                geometry: countryGeometry,
                                defaultColor: colors.textTertiary,
                                selectedColor: colors.cyan,
                                surfaceColor: colors.card,
                                checkForegroundColor: colorScheme.onPrimary,
                              ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          decoration: BoxDecoration(
                            color: colors.card.withValues(alpha: .88),
                            border: Border(
                              top: BorderSide(
                                color: colors.separator,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: colors.textPrimary,
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Text(
                                  location.flag,
                                  style: const TextStyle(fontSize: 27),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _connectedLabel(context, 'connected'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: colors.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      location.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: colors.textPrimary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.success.withValues(alpha: .14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _connectedLabel(context, 'stable'),
                                  style: TextStyle(
                                    color: colors.success,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  children: [
                    _ConnectedInfoRow(
                      label: _connectedLabel(context, 'city'),
                      value: location.name,
                    ),
                    _ConnectedInfoRow(
                      label: _connectedLabel(context, 'ip'),
                      value: virtualIp ?? '',
                    ),
                    _ConnectedInfoRow(
                      label: l10n.uptimeLabel,
                      value: _formatDuration(state.uptime),
                      valueColor: colors.success,
                      showDivider: false,
                    ),
                    const SizedBox(height: 12),
                    _SlideToDisconnect(
                      label: _connectedLabel(context, 'slide'),
                      onDisconnect: () => _runVpnOperation(
                        context,
                        message: l10n.loadingDialogMessage,
                        operation: state.disconnect,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _maskedIp(String? ip) {
    if (ip == null || ip.trim().isEmpty) return '—';
    final parts = ip.trim().split('.');
    if (parts.length != 4) return ip;
    return '${parts[0]}.${parts[1]}.xx.${parts[3]}';
  }

  static String _formatDuration(Duration duration) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(duration.inHours)}:'
        '${twoDigits(duration.inMinutes.remainder(60))}:'
        '${twoDigits(duration.inSeconds.remainder(60))}';
  }

  static String _connectedLabel(BuildContext context, String type) {
    final language = Localizations.localeOf(context).languageCode;
    return switch ((language, type)) {
      ('vi', 'city') => 'Thành phố',
      ('vi', 'ip') => 'IP ảo',
      ('vi', 'connected') => 'Đang kết nối tới',
      ('vi', 'stable') => 'Ổn định',
      ('vi', 'slide') => 'Trượt để ngắt kết nối',
      ('zh', 'city') => '城市',
      ('zh', 'ip') => '虚拟 IP',
      ('zh', 'connected') => '已连接至',
      ('zh', 'stable') => '稳定',
      ('zh', 'slide') => '滑动断开连接',
      ('ar', 'city') => 'المدينة',
      ('ar', 'ip') => 'IP افتراضي',
      ('ar', 'connected') => 'متصل بـ',
      ('ar', 'stable') => 'مستقر',
      ('ar', 'slide') => 'اسحب لقطع الاتصال',
      ('th', 'city') => 'เมือง',
      ('th', 'ip') => 'IP เสมือน',
      ('th', 'connected') => 'เชื่อมต่อกับ',
      ('th', 'stable') => 'เสถียร',
      ('th', 'slide') => 'เลื่อนเพื่อตัดการเชื่อมต่อ',
      (_, 'city') => 'City',
      (_, 'ip') => 'Virtual IP',
      (_, 'connected') => 'Connected to',
      (_, 'stable') => 'Stable',
      _ => 'Slide to disconnect',
    };
  }

  static final Map<String, _WorldMapCountryGeometry>
      _worldMapCountryGeometries = _buildWorldMapCountryGeometries();

  // The world-map asset omits some very small countries, including Singapore.
  // These normalized coordinates use the same equirectangular projection as
  // the map asset, so a marker can still be rendered over their location.
  static const Map<String, _WorldMapCountryGeometry>
      _fallbackCountryGeometries = {
    'SG': _WorldMapCountryGeometry(
      center: Offset(0.7884, 0.5780),
      zoom: 6,
    ),
  };

  static Map<String, _WorldMapCountryGeometry>
      _buildWorldMapCountryGeometries() {
    final worldMap = jsonDecode(SMapWorld.instructions) as Map<String, dynamic>;
    final countries = worldMap['i'] as List<dynamic>;
    final bounds = <String, List<double>>{};
    final coordinatePattern = RegExp(r'-?\d*\.?\d+');

    for (final item in countries) {
      final country = item as Map<String, dynamic>;
      final iso2 = (country['u'] as String).toUpperCase();
      final paths = country['i'] as List<dynamic>;
      final countryBounds = bounds.putIfAbsent(
        iso2,
        () => [
          double.infinity,
          double.infinity,
          double.negativeInfinity,
          double.negativeInfinity,
        ],
      );

      for (final path in paths) {
        final values = coordinatePattern
            .allMatches(path as String)
            .map((match) => double.parse(match.group(0)!))
            .toList();
        for (var index = 0; index + 1 < values.length; index += 2) {
          countryBounds[0] = math.min(countryBounds[0], values[index]);
          countryBounds[2] = math.max(countryBounds[2], values[index]);
          countryBounds[1] = math.min(countryBounds[1], values[index + 1]);
          countryBounds[3] = math.max(countryBounds[3], values[index + 1]);
        }
      }
    }

    return bounds.map((iso2, countryBounds) {
      final minX = countryBounds[0];
      final minY = countryBounds[1];
      final maxX = countryBounds[2];
      final maxY = countryBounds[3];
      final width = maxX - minX;
      final height = maxY - minY;
      final zoom = math.min(.5 / width, .6 / height).clamp(1.8, 6.0);

      return MapEntry(
        iso2,
        _WorldMapCountryGeometry(
          center: Offset((minX + maxX) / 2, (minY + maxY) / 2),
          zoom: zoom,
        ),
      );
    });
  }

  static _WorldMapCountryGeometry? _mapGeometryForCountry(String iso2) {
    final normalizedIso2 = iso2.trim().toUpperCase();
    return _worldMapCountryGeometries[normalizedIso2] ??
        _fallbackCountryGeometries[normalizedIso2];
  }
}

class _ConnectedInfoRow extends StatelessWidget {
  const _ConnectedInfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: colors.separator))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: valueColor ?? colors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideToDisconnect extends StatefulWidget {
  const _SlideToDisconnect({
    required this.label,
    required this.onDisconnect,
  });

  final String label;
  final Future<void> Function() onDisconnect;

  @override
  State<_SlideToDisconnect> createState() => _SlideToDisconnectState();
}

class _SlideToDisconnectState extends State<_SlideToDisconnect> {
  static const _thumbSize = 48.0;
  double _offset = 0;
  bool _isDisconnecting = false;

  void _updateDrag(DragUpdateDetails details, double maxOffset) {
    if (_isDisconnecting) return;
    final direction = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    setState(() {
      _offset = (_offset + details.delta.dx * direction)
          .clamp(0.0, maxOffset)
          .toDouble();
    });
  }

  Future<void> _endDrag(double maxOffset) async {
    if (_isDisconnecting) return;
    if (maxOffset > 0 && _offset >= maxOffset * .72) {
      setState(() {
        _offset = maxOffset;
        _isDisconnecting = true;
      });
      try {
        await widget.onDisconnect();
      } finally {
        if (mounted) {
          setState(() {
            _offset = 0;
            _isDisconnecting = false;
          });
        }
      }
    } else {
      setState(() => _offset = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return SizedBox(
      width: double.infinity,
      child: Semantics(
        button: true,
        label: widget.label,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxOffset =
                math.max(0.0, constraints.maxWidth - _thumbSize - 8).toDouble();
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (details) =>
                  _updateDrag(details, maxOffset),
              onHorizontalDragEnd: (_) => _endDrag(maxOffset),
              child: Container(
                height: 56,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.error.withValues(alpha: .20),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: colors.error.withValues(alpha: .24),
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 58),
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.error,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      left: isRtl ? null : _offset,
                      right: isRtl ? _offset : null,
                      child: Container(
                        width: _thumbSize,
                        height: _thumbSize,
                        decoration: BoxDecoration(
                          color: colors.error,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: colors.error.withValues(alpha: .32),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: _isDisconnecting
                            ? Padding(
                                padding: const EdgeInsets.all(14),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Theme.of(context).colorScheme.onError,
                                ),
                              )
                            : Icon(
                                Icons.power_settings_new_rounded,
                                color: Theme.of(context).colorScheme.onError,
                                size: 22,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WorldMapCountryGeometry {
  final Offset center;
  final double zoom;

  const _WorldMapCountryGeometry({
    required this.center,
    required this.zoom,
  });
}

class _InteractiveCountryMap extends StatefulWidget {
  final String iso2;
  final _WorldMapCountryGeometry geometry;
  final Color defaultColor;
  final Color selectedColor;
  final Color surfaceColor;
  final Color checkForegroundColor;

  const _InteractiveCountryMap({
    super.key,
    required this.iso2,
    required this.geometry,
    required this.defaultColor,
    required this.selectedColor,
    required this.surfaceColor,
    required this.checkForegroundColor,
  });

  @override
  State<_InteractiveCountryMap> createState() => _InteractiveCountryMapState();
}

class _InteractiveCountryMapState extends State<_InteractiveCountryMap>
    with SingleTickerProviderStateMixin {
  static const _minScale = 1.0;
  static const _maxScale = 8.0;

  late final TransformationController _transformationController;
  late final AnimationController _focusController;
  Matrix4Tween? _focusTween;
  Size? _viewportSize;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    _focusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..addListener(_updateFocusAnimation);
  }

  void _updateFocusAnimation() {
    final tween = _focusTween;
    if (tween == null) return;
    final progress = Curves.easeInOutCubic.transform(_focusController.value);
    _transformationController.value = tween.transform(progress);
  }

  Matrix4 _focusMatrix(Size size) {
    final scale = widget.geometry.zoom;
    final countryPosition = Offset(
      widget.geometry.center.dx * size.width,
      widget.geometry.center.dy * size.height,
    );
    final viewportCenter = Offset(size.width / 2, size.height / 2);
    final translation = viewportCenter - countryPosition * scale;
    return Matrix4.identity()
      ..translate(translation.dx, translation.dy)
      ..scale(scale);
  }

  void _startFocusAnimation(Size size) {
    if (_viewportSize == size) return;
    _viewportSize = size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusTween = Matrix4Tween(
        begin: Matrix4.identity(),
        end: _focusMatrix(size),
      );
      if (MediaQuery.disableAnimationsOf(context)) {
        _focusController.value = 1;
      } else {
        _focusController.forward(from: 0);
      }
    });
  }

  void _setScale(double requestedScale) {
    final size = _viewportSize;
    if (size == null) return;
    _focusController.stop();
    final currentMatrix = _transformationController.value;
    final currentScale = currentMatrix.getMaxScaleOnAxis();
    final newScale = requestedScale.clamp(_minScale, _maxScale);
    if ((currentScale - newScale).abs() < .001) return;

    final viewportCenter = Offset(size.width / 2, size.height / 2);
    final sceneCenter = _transformationController.toScene(viewportCenter);
    final translation = viewportCenter - sceneCenter * newScale;
    _transformationController.value = Matrix4.identity()
      ..translate(translation.dx, translation.dy)
      ..scale(newScale);
  }

  void _zoomBy(double factor) {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    _setScale(currentScale * factor);
  }

  @override
  void dispose() {
    _focusController
      ..removeListener(_updateFocusAnimation)
      ..dispose();
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          _startFocusAnimation(size);

          return Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  minScale: _minScale,
                  maxScale: _maxScale,
                  panEnabled: true,
                  scaleEnabled: true,
                  boundaryMargin: const EdgeInsets.all(80),
                  onInteractionStart: (_) => _focusController.stop(),
                  child: SizedBox.fromSize(
                    size: size,
                    child: RepaintBoundary(
                      child: SimpleMap(
                        instructions: SMapWorld.instructions,
                        defaultColor: widget.defaultColor,
                        colors: {widget.iso2: widget.selectedColor},
                        countryBorder: CountryBorder(
                          color: widget.surfaceColor,
                          width: .7,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _transformationController,
                    builder: (context, _) {
                      final countryPosition = Offset(
                        widget.geometry.center.dx * size.width,
                        widget.geometry.center.dy * size.height,
                      );
                      final markerPosition = MatrixUtils.transformPoint(
                        _transformationController.value,
                        countryPosition,
                      );
                      final checkProgress =
                          ((_focusController.value - .62) / .38)
                              .clamp(0.0, 1.0);
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: markerPosition.dx - 11,
                            top: markerPosition.dy - 11,
                            child: Opacity(
                              opacity: checkProgress,
                              child: Transform.scale(
                                scale: .55 + (.45 * checkProgress),
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: widget.selectedColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: widget.surfaceColor,
                                      width: 2.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: widget.selectedColor
                                            .withValues(alpha: .55),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: widget.checkForegroundColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: widget.surfaceColor.withValues(alpha: .9),
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .12),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _mapControlButton(
                        icon: Icons.add_rounded,
                        onPressed: () => _zoomBy(1.5),
                      ),
                      _mapControlButton(
                        icon: Icons.remove_rounded,
                        onPressed: () => _zoomBy(1 / 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _mapControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      color: widget.selectedColor,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      visualDensity: VisualDensity.compact,
    );
  }
}

class PremiumCircuitPainter extends CustomPainter {
  final Color color;
  final bool isConnected;

  PremiumCircuitPainter({required this.color, required this.isConnected});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(isConnected ? 0.15 : 0.08)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    // Premium golden circuit rings
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(
        center,
        radius - (i * 8),
        paint..strokeWidth = 1.5 - (i * 0.3),
      );
    }

    // Diamond pattern nodes
    final diamondPaint = Paint()
      ..color = color.withOpacity(isConnected ? 0.3 : 0.15)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 6; i++) {
      final angle = i / 6 * 2 * math.pi;
      final x = center.dx + math.cos(angle) * radius;
      final y = center.dy + math.sin(angle) * radius;

      // Draw diamond shapes at circuit nodes
      _drawDiamond(canvas, Offset(x, y), 3, diamondPaint);
    }
  }

  void _drawDiamond(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - size)
      ..lineTo(center.dx + size, center.dy)
      ..lineTo(center.dx, center.dy + size)
      ..lineTo(center.dx - size, center.dy)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SecurityParticlePainter extends CustomPainter {
  final double progress;
  static final List<Map<String, double>> _particlePositions = [];
  static final math.Random random = math.Random();
  static const int _particleCount = 0;
  static const int _lineCount = 0;

  SecurityParticlePainter(this.progress) {
    if (_particlePositions.isEmpty) {
      for (int i = 0; i < _particleCount; i++) {
        _particlePositions.add({
          'dx': random.nextDouble(),
          'dy': random.nextDouble(),
          'radius': random.nextDouble() * 3 + 2,
          'distance': random.nextDouble() * 80 + 40,
        });
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Sử dụng một paint duy nhất cho tất cả các hạt
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.fill;

    // Vẽ các hạt với vị trí được cache
    final angle = progress * 2 * math.pi * math.pi;
    for (final particle in _particlePositions) {
      final dx = particle['dx']! * size.width;
      final dy = particle['dy']! * size.height;
      final radius = particle['radius']!;
      final distance = particle['distance']!;

      final x = dx + math.cos(angle) * distance;
      final y = dy + math.sin(angle) * distance;

      // Thay thế RadialGradient bằng một hình tròn đơn giản
      canvas.drawCircle(Offset(x, y), radius, paint);
    }

    // Vẽ các đường khi progress > 0.5, không sử dụng blur
    if (progress > 0.5) {
      final linePaint = Paint()
        ..color = Colors.white.withOpacity(0.05)
        ..strokeWidth = 1;

      for (int i = 0; i < _lineCount; i++) {
        final startX = random.nextDouble() * size.width;
        final startY = random.nextDouble() * size.height;
        final endX = startX + math.cos(angle) * 30;
        final endY = startY + math.sin(angle) * 30;

        canvas.drawLine(
          Offset(startX, startY),
          Offset(endX, endY),
          linePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant SecurityParticlePainter oldDelegate) {
    // OPTIMIZED: Much less frequent repaints (0.1 instead of 0.05)
    return (oldDelegate.progress - progress).abs() > 0.1;
  }
}

// Wave animation painter
class WavePainter extends CustomPainter {
  final double animation;
  final Color color;
  final bool isConnected;

  WavePainter({
    required this.animation,
    required this.color,
    required this.isConnected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    final width = size.width;
    final height = size.height;

    // Create a wave pattern
    path.moveTo(0, height / 2);

    for (double i = 0; i < width; i++) {
      final x = i;
      final waveHeight = isConnected ? 6.0 : 3.0;
      final y = height / 2 +
          math.sin((x / width * 4 * math.pi) + (animation * 2 * math.pi)) *
              waveHeight;
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);

    // Add data points
    if (isConnected) {
      final pointPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      for (int i = 0; i < 5; i++) {
        final x = width * (0.2 + i * 0.15);
        final waveHeight = 6.0;
        final y = height * 0.5 +
            math.sin((x / width * 4 * math.pi) + (animation * 2 * math.pi)) *
                waveHeight;

        canvas.drawCircle(Offset(x, y), 2, pointPaint);
      }
    }
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.color != color ||
        oldDelegate.isConnected != isConnected;
  }
}

// Circuit board pattern painter
class CircuitPainter extends CustomPainter {
  final Color color;
  final bool isConnected;

  CircuitPainter({
    required this.color,
    required this.isConnected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(isConnected ? 0.7 : 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final nodePaint = Paint()
      ..color = color.withOpacity(isConnected ? 0.8 : 0.5)
      ..style = PaintingStyle.fill;

    final width = size.width;
    final height = size.height;

    // Draw circuit lines
    // Horizontal lines
    canvas.drawLine(Offset(width * 0.2, height * 0.3),
        Offset(width * 0.8, height * 0.3), paint);
    canvas.drawLine(Offset(width * 0.1, height * 0.7),
        Offset(width * 0.9, height * 0.7), paint);

    // Vertical lines
    canvas.drawLine(Offset(width * 0.3, height * 0.1),
        Offset(width * 0.3, height * 0.5), paint);
    canvas.drawLine(Offset(width * 0.7, height * 0.5),
        Offset(width * 0.7, height * 0.9), paint);

    // Diagonal lines
    canvas.drawLine(Offset(width * 0.3, height * 0.5),
        Offset(width * 0.5, height * 0.7), paint);
    canvas.drawLine(Offset(width * 0.7, height * 0.5),
        Offset(width * 0.5, height * 0.3), paint);

    // Draw circuit nodes
    canvas.drawCircle(Offset(width * 0.3, height * 0.3), 2, nodePaint);
    canvas.drawCircle(Offset(width * 0.7, height * 0.3), 2, nodePaint);
    canvas.drawCircle(Offset(width * 0.3, height * 0.7), 2, nodePaint);
    canvas.drawCircle(Offset(width * 0.7, height * 0.7), 2, nodePaint);
    canvas.drawCircle(Offset(width * 0.5, height * 0.5), 3, nodePaint);
  }

  @override
  bool shouldRepaint(CircuitPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.isConnected != isConnected;
  }
}

/// Guest Bottom Banner - Safe position above navigation
class VpnGuestBottomBanner extends StatelessWidget {
  const VpnGuestBottomBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VpnLogic>(builder: (logic) {
      if (!logic.isGuestUser || logic.isGuestBannerHidden) {
        return const SizedBox.shrink();
      }
      final l10n = AppLocalizations.of(context);
      return Container(
        width: double.infinity,
        color: context.appColors.cardLight,
        foregroundDecoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: context.appColors.primary, width: 1),
          ),
        ),
        margin: const EdgeInsets.only(bottom: 25),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: context.appColors.cyan,
              size: 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.guestUserBannerMessage,
                style: TextStyle(
                  color: context.appColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            // Login Button
            GestureDetector(
              onTap: () => AppNavigator.to<void>(AppRoutes.loginScreen),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: context.appColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.guestUserBannerButton,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            // Snooze Button (24h)
            GestureDetector(
              onTap: logic.snoozeGuestBanner,
              child: Container(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.close,
                  color: context.appColors.textSecondary,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
