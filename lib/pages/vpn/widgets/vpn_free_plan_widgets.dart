part of '../vpn_view.dart';

class _FreePlanCard extends StatefulWidget {
  const _FreePlanCard();

  @override
  State<_FreePlanCard> createState() => _FreePlanCardState();
}

class _FreePlanCardState extends State<_FreePlanCard> {
  // Cooldown logic moved to ModernServerPicker

  // Simplified Free Plan Card - cooldown logic moved to ModernServerPicker

  @override
  Widget build(BuildContext context) {
    // 🎯 Responsive free plan card with iPhone optimizations
    return Container(
      width: double.infinity,
      margin: ResponsiveConfig.getCardMargin(context, vertical: 0),
      decoration: _planCardDecoration(),
      child: Padding(
        padding: context.responsiveSpacing(
          defaultSpacing: const EdgeInsets.all(20),
          seSpacing: const EdgeInsets.all(16),
          plusSpacing: const EdgeInsets.all(17),
          standardSpacing: const EdgeInsets.all(18),
          largeSpacing: const EdgeInsets.all(19),
          proSpacing: const EdgeInsets.all(18),
          proMaxSpacing: const EdgeInsets.all(20),
        ),
        child: Column(
          children: [
            // Content with integrated button layout
            Row(
              children: [
                // Content Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // FREE Badge
                      Container(
                        padding: context.responsiveSpacing(
                          defaultSpacing: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          seSpacing: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          plusSpacing: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3.5),
                          standardSpacing: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3.5),
                          largeSpacing: const EdgeInsets.symmetric(
                              horizontal: 9.5, vertical: 4),
                          proSpacing: const EdgeInsets.symmetric(
                              horizontal: 9.5, vertical: 4),
                          proMaxSpacing: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              ModernColors.surfaceBadgeStart,
                              ModernColors.surfaceBadgeEnd
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          AppLocalizations.of(context).freePlan,
                          style: TextStyle(
                            color: ModernColors.textOnBadge,
                            fontSize: context.responsiveFontSize(
                              defaultSize: 12,
                              seSize: 10,
                              plusSize: 11,
                              standardSize: 11.5,
                              largeSize: 11.5,
                              proSize: 11.5,
                              proMaxSize: 11,
                            ),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),

                      const SizedBox(height: 4),

                      // Description with dynamic country name
                      _VpnLogicBuilder(
                        builder: (context, state) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context)
                                    .freePlanDescription,
                                style: TextStyle(
                                  color: context.appColors.textPrimary,
                                  fontSize: context.responsiveFontSize(
                                    defaultSize: 14,
                                    seSize: 12,
                                    plusSize: 12.5,
                                    standardSize: 13,
                                    largeSize: 13.5,
                                    proSize: 13,
                                    proMaxSize: 14,
                                  ),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.electric_bolt_outlined,
                                      color: ModernColors.iconAccent, size: 16),
                                  SizedBox(width: 6),
                                  Text(
                                    AppLocalizations.of(context)
                                        .fastestServerName,
                                    style: TextStyle(
                                      color: context.appColors.textPrimary,
                                      fontSize: context.responsiveFontSize(
                                        defaultSize: 14,
                                        seSize: 12,
                                        plusSize: 12.5,
                                        standardSize: 13,
                                        largeSize: 13.5,
                                        proSize: 13,
                                        proMaxSize: 14,
                                      ),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Compact "Đổi server" Button (right side, integrated)
                CustomButton(
                  text: AppLocalizations.of(context).changeServerShort,
                  fullWidth: false,
                  width: context.responsiveSize(
                    defaultSize: 110,
                    seSize: 90,
                    plusSize: 95,
                    standardSize: 100,
                    largeSize: 105,
                    proSize: 100,
                    proMaxSize: 110,
                  ),
                  height: context.responsiveSize(
                    defaultSize: 36,
                    seSize: 30,
                    plusSize: 32,
                    standardSize: 34,
                    largeSize: 35,
                    proSize: 34,
                    proMaxSize: 36,
                  ),
                  variant: CustomButtonVariant.outline,
                  backgroundColor: Colors.white.withValues(alpha: .2),
                  foregroundColor: Colors.white,
                  borderColor: Colors.white.withValues(alpha: .2),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  textStyle: TextStyle(
                    fontSize: context.responsiveFontSize(
                      defaultSize: 13,
                      seSize: 11,
                      plusSize: 11.5,
                      standardSize: 12,
                      largeSize: 12.5,
                      proSize: 12,
                      proMaxSize: 12,
                    ),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                  onPressed: () => Get.find<VpnLogic>().requestLocationChange(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Tip card encouraging upgrade while highlighting truly free/no-ads policy
class _FreeUpgradeTipCard extends StatelessWidget {
  const _FreeUpgradeTipCard();

  @override
  Widget build(BuildContext context) {
    // Compact margin: preserve horizontal from ResponsiveConfig, reduce vertical
    final baseMargin = ResponsiveConfig.getCardMargin(context);
    final compactMargin = EdgeInsets.fromLTRB(
      baseMargin.left,
      context.responsiveSize(
        defaultSize: 6,
        seSize: 4,
        plusSize: 5,
        standardSize: 5,
        largeSize: 6,
        proSize: 5,
        proMaxSize: 6,
      ),
      baseMargin.right,
      context.responsiveSize(
        defaultSize: 6,
        seSize: 4,
        plusSize: 5,
        standardSize: 5,
        largeSize: 6,
        proSize: 5,
        proMaxSize: 6,
      ),
    );

    final content = Container(
      width: double.infinity,
      padding: context.responsiveSpacing(
        defaultSpacing: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        seSpacing: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        plusSpacing: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        standardSpacing:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        largeSpacing: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        proSpacing: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        proMaxSpacing: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: ModernColors.surfacePremium,
        border: Border.all(
          color: Color(0xFF4B4F74),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon section
          Container(
            width: context.responsiveSize(
              defaultSize: 32,
              seSize: 26,
              plusSize: 28,
              standardSize: 30,
              largeSize: 32,
              proSize: 30,
              proMaxSize: 32,
            ),
            height: context.responsiveSize(
              defaultSize: 32,
              seSize: 26,
              plusSize: 28,
              standardSize: 30,
              largeSize: 32,
              proSize: 30,
              proMaxSize: 32,
            ),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ModernColors.surfaceIconCircle,
            ),
            child: Center(
              child: Icon(Icons.diamond_outlined,
                  color: context.appColors.textPrimary, size: 15),
            ),
          ),
          SizedBox(
              width: context.responsiveSize(
            defaultSize: 10,
            seSize: 6,
            plusSize: 8,
            standardSize: 8,
            largeSize: 10,
            proSize: 8,
            proMaxSize: 10,
          )),
          // Texts section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).upgradeTipTitle,
                        style: TextStyle(
                          color: context.appColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: context.responsiveFontSize(
                            defaultSize: 15,
                            seSize: 13.5,
                            plusSize: 14,
                            standardSize: 14,
                            largeSize: 15,
                            proSize: 14,
                            proMaxSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                    height: context.responsiveSize(
                  defaultSize: 3,
                  seSize: 2,
                  plusSize: 2,
                  standardSize: 2,
                  largeSize: 3,
                  proSize: 2,
                  proMaxSize: 3,
                )),
                Text(
                  AppLocalizations.of(context).upgradeTipBody,
                  style: TextStyle(
                    color: context.appColors.textSecondary,
                    height: 1.25,
                    fontWeight: FontWeight.w500,
                    fontSize: context.responsiveFontSize(
                      defaultSize: 13,
                      seSize: 12,
                      plusSize: 12.5,
                      standardSize: 12.5,
                      largeSize: 13,
                      proSize: 12.5,
                      proMaxSize: 13,
                    ),
                  ),
                  softWrap: true,
                ),
              ],
            ),
          ),
          SizedBox(
              width: context.responsiveSize(
            defaultSize: 8,
            seSize: 6,
            plusSize: 6,
            standardSize: 6,
            largeSize: 8,
            proSize: 6,
            proMaxSize: 8,
          )),
          Icon(
            Icons.chevron_right_rounded,
            color: context.appColors.textSecondary,
            size: context.responsiveSize(
              defaultSize: 18,
              seSize: 16,
              plusSize: 17,
              standardSize: 17,
              largeSize: 18,
              proSize: 17,
              proMaxSize: 18,
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: () {
        AppNavigator.openPackages<void>(showLeading: true);
      },
      child: Container(
        width: double.infinity,
        margin: compactMargin,
        child: content,
      ),
    );
  }
}

// Free Connect Button - Same as Premium Button (Separate Widget)
class _FreeConnectButton extends StatelessWidget {
  final bool isFreePlan;
  const _FreeConnectButton({required this.isFreePlan});

  @override
  Widget build(BuildContext context) {
    return _VpnLogicBuilder(
      builder: (context, state) {
        final isConnected = state.status.isConnected;
        final l10n = AppLocalizations.of(context);

        if (isConnected) {
          return _ConnectButton.buildConnectedLocationCard(
            context,
            l10n,
            state,
            const Color(0xFFFFD700),
          );
        }

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              if (state.status.isConnected) {
                await _runVpnOperation(
                  context,
                  message: l10n.loadingDialogMessage,
                  operation: state.disconnect,
                );
              } else if (state.status.isDisconnected) {
                // Check if this is first time iOS connection
                if (Platform.isIOS &&
                    await _ConnectButton._isFirstTimeIOSConnection()) {
                  await _ConnectButton._showIOSFirstTimeDialog(context);
                } else {
                  if (isFreePlan) {
                    HumbleMessageService.maybeShowHumbleMessage(
                      context,
                      onContinue: () async {
                        await _runVpnOperation(
                          context,
                          message: l10n.connectingToServer,
                          operation: state.connect,
                        );
                      },
                    );
                  } else {
                    await _runVpnOperation(
                      context,
                      message: l10n.connectingToServer,
                      operation: state.connect,
                    );
                  }
                }
              }
            },
            borderRadius: BorderRadius.circular(999),
            splashColor: context.appColors.cyan.withValues(alpha: .12),
            highlightColor: context.appColors.primary.withValues(alpha: .08),
            child: _PowerConnectButtonFace(
              label: l10n.connect,
              size: context.responsiveSize(
                defaultSize: 220,
                seSize: 176,
                plusSize: 186,
                standardSize: 196,
                largeSize: 208,
                proSize: 202,
                proMaxSize: 220,
              ),
            ),
          ),
        );
      },
    );
  }
}

// Premium VIP Connect Button
