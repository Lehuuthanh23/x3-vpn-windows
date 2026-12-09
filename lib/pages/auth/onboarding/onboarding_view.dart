import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/theme/app_colors.dart';
import 'package:x3vpn/pages/auth/onboarding/onboarding_logic.dart';
import 'package:x3vpn/widgets/base_page.dart';
import 'package:x3vpn/widgets/custom_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _background = Color(0xFF202844);
  static const _accent = Color(0xFF35C4CC);
  static const _buttonBlue = Color(0xFF3567C7);

  final PageController _pageController = PageController();
  late final OnboardingLogic _logic;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _logic = Get.find<OnboardingLogic>();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<_OnboardingPageData> _pages(AppLocalizations l10n) => [
        _OnboardingPageData(
          eyebrow: 'X3VPN - SECURITY AND NO ADS',
          title: l10n.onboardingTitle1,
          description: l10n.onboardingDesc1,
          animation: 'assets/images/lottie/on-boarding01.json',
        ),
        _OnboardingPageData(
          eyebrow: "IT'S OUR PROMISE",
          title: l10n.onboardingTitle2,
          description: l10n.onboardingDesc2,
          animation: 'assets/images/lottie/on-boarding02.json',
        ),
        _OnboardingPageData(
          eyebrow: 'RESPECT YOUR PRIVACY',
          title: l10n.onboardingTitle3,
          description: l10n.onboardingDesc3,
          animation: 'assets/images/lottie/on-boarding03.json',
        ),
      ];

  Future<void> _finish() => _logic.completeOnboarding();

  void _nextPage() {
    HapticFeedback.lightImpact();
    _pageController.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = _pages(l10n);
    final isLastPage = _currentPage == pages.length - 1;

    return BasePage(
      safeAreaTop: false,
      backgroundColor: _background,
      body: ColoredBox(
        color: _background,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 22, 28, 22),
            child: Column(
              children: [
                _SegmentedProgress(
                  currentPage: _currentPage,
                  pageCount: pages.length,
                  accent: _accent,
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pages.length,
                    onPageChanged: (page) {
                      setState(() => _currentPage = page);
                      _logic.onPageChanged(page, pages.length);
                    },
                    itemBuilder: (context, index) =>
                        _OnboardingPage(data: pages[index], accent: _accent),
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: isLastPage
                      ? CustomButton(
                          key: const ValueKey('get-started'),
                          text: l10n.onboardingGetStarted,
                          fullWidth: true,
                          height: 64,
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          backgroundColor: _buttonBlue,
                          foregroundColor: Colors.white,
                          textStyle: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                          ),
                          onPressed: _finish,
                        )
                      : Row(
                          key: const ValueKey('page-controls'),
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CustomButton(
                              text: l10n.onboardingSkip,
                              fullWidth: false,
                              width: 104,
                              height: 48,
                              variant: CustomButtonVariant.outline,
                              foregroundColor: Colors.white,
                              borderColor: Colors.white.withValues(alpha: .20),
                              backgroundColor:
                                  Colors.white.withValues(alpha: .20),
                              borderRadius: BorderRadius.circular(16),
                              textStyle: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                              onPressed: _finish,
                            ),
                            _CircularNextButton(
                              progress: (_currentPage + 1) / pages.length,
                              onPressed: _nextPage,
                              accent: _buttonBlue,
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data, required this.accent});

  final _OnboardingPageData data;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 620;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.eyebrow,
              style: TextStyle(
                color: context.appColors.textPrimary.withValues(alpha: .86),
                fontSize: compact ? 14 : 16,
                fontWeight: FontWeight.w700,
                letterSpacing: .3,
              ),
            ),
            SizedBox(height: compact ? 8 : 16),
            Center(
              child: Lottie.asset(
                data.animation,
                fit: BoxFit.contain,
                repeat: true,
                width: compact ? 329 : 340,
                height: compact ? 329 : 340,
              ),
            ),
            SizedBox(height: 32),
            _AccentTitle(text: data.title, accent: accent, compact: compact),
            SizedBox(height: compact ? 8 : 14),
            Text(
              data.description,
              maxLines: compact ? 4 : 5,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: context.appColors.textPrimary.withValues(alpha: .82),
                fontSize: compact ? 15 : 16,
                height: 1.45,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AccentTitle extends StatelessWidget {
  const _AccentTitle({
    required this.text,
    required this.accent,
    required this.compact,
  });

  final String text;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final words = text.split(RegExp(r'\s+'));
    final style = TextStyle(
      color: Colors.white,
      fontSize: compact ? 26 : 31,
      height: 1.12,
      fontWeight: FontWeight.w800,
      letterSpacing: -.5,
    );

    if (words.length < 3) return Text(text, style: style);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${words.first} ', style: style),
          TextSpan(
            text: '${words.sublist(1, words.length - 1).join(' ')} ',
            style: style.copyWith(color: accent),
          ),
          TextSpan(text: words.last, style: style),
        ],
      ),
    );
  }
}

class _SegmentedProgress extends StatelessWidget {
  const _SegmentedProgress({
    required this.currentPage,
    required this.pageCount,
    required this.accent,
  });

  final int currentPage;
  final int pageCount;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(pageCount, (index) {
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            height: 5,
            margin:
                EdgeInsetsDirectional.only(end: index < pageCount - 1 ? 6 : 0),
            decoration: BoxDecoration(
              color: index <= currentPage
                  ? accent
                  : context.appColors.textSecondary.withValues(alpha: .42),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      }),
    );
  }
}

class _CircularNextButton extends StatelessWidget {
  const _CircularNextButton({
    required this.progress,
    required this.onPressed,
    required this.accent,
  });

  final double progress;
  final VoidCallback onPressed;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).onboardingNext,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 76,
          height: 76,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 3,
                  color: accent,
                  backgroundColor:
                      context.appColors.textSecondary.withValues(alpha: .42),
                ),
              ),
              Container(
                width: 62,
                height: 62,
                decoration:
                    BoxDecoration(color: accent, shape: BoxShape.circle),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.animation,
  });

  final String eyebrow;
  final String title;
  final String description;
  final String animation;
}
