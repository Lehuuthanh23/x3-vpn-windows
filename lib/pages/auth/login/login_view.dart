import 'dart:io' show Platform;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:x3vpn/core/localization/app_localizations.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/pages/auth/login/login_logic.dart';
import 'package:x3vpn/routes/app_navigator.dart';
import 'package:x3vpn/widgets/custom_button.dart';
import 'package:x3vpn/widgets/base_page.dart';

import '../../../widgets/touch_close_keyboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

const double _kDividerPadding = 12.0;
const Color _loginBackground = Color(0xFF202844);
const Color _loginSurface = Color(0xFF1C2340);
const Color _loginBorder = Color(0xFF3B4263);
const Color _loginMuted = Color(0xFFB8BACA);
const Color _loginBlue = Color(0xFF3564C3);

class _LoginScreenState extends State<LoginScreen> {
  late final LoginLogic _logic;
  late final TapGestureRecognizer _changeEmailRecognizer;
  final Map<String, TapGestureRecognizer> _linkRecognizers = {};
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _otpFocusNode = FocusNode();

  GlobalKey<FormState> get _formKey => _logic.formKey;
  TextEditingController get _emailController => _logic.emailController;
  TextEditingController get _otpController => _logic.otpController;
  bool get _showOtpField => _logic.showOtpField;
  bool get _isLoading => _logic.isLoading;
  String? get _email => _logic.email;

  @override
  void initState() {
    super.initState();
    _logic = Get.find<LoginLogic>();
    _changeEmailRecognizer = TapGestureRecognizer()..onTap = _goBackToEmail;
  }

  @override
  void dispose() {
    _changeEmailRecognizer.dispose();
    _emailFocusNode.dispose();
    _otpFocusNode.dispose();
    for (final recognizer in _linkRecognizers.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  Future<void> _onContinue() => _logic.continueWithEmail(context);
  Future<void> _onVerifyOtp() => _logic.verifyOtp(context);
  Future<void> _onResendCode() => _logic.resendCode(context);
  void _goBackToEmail() => _logic.backToEmail();
  Future<void> _loginWithApple() => _logic.loginWithApple(context);
  Future<void> _loginWithGoogle() => _logic.loginWithGoogle(context);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = L10n.of(context);

    return GetBuilder<LoginLogic>(
      builder: (_) => TouchCloseSoftKeyboard(
        child: BasePage(
          backgroundColor: _loginBackground,
          resizeToAvoidBottomInset: true,
          safeAreaTop: false,
          showLeading: true,
          onLeadingTap: _showOtpField ? _goBackToEmail : null,
          title: _showOtpField
              ? L10n.of(context).enterOtpCode
              : L10n.of(context).loginTitle,
          body: SafeArea(
            child: LayoutBuilder(builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 42,
                    maxWidth: 720,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildBrand(),
                        SizedBox(height: _showOtpField ? 28 : 36),
                        if (_showOtpField)
                          _buildOtpContent(l10n, theme)
                        else
                          _buildLoginContent(l10n, theme),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildBrand() => Center(
        child: SizedBox(
          width: 210,
          height: 112,
          child: Lottie.asset(
            'assets/images/lottie/logox3-app.json',
            fit: BoxFit.contain,
            repeat: true,
          ),
        ),
      );

  Widget _buildLoginContent(AppLocalizations l10n, ThemeData theme) {
    return Expanded(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.chooseSignInMethod,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                height: 1.2,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 30),
            _buildSocialButtons(theme, l10n),
            const SizedBox(height: 24),
            _buildOrDivider(theme, l10n),
            const SizedBox(height: 24),
            _buildEmailField(l10n),
            const SizedBox(height: 20),
            _buildActionButton(l10n),
            const Spacer(),
            const SizedBox(height: 30),
            _buildTermsAndPolicy(l10n, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpContent(AppLocalizations l10n, ThemeData theme) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.enterOtpToContinue,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              height: 1.25,
              fontSize: 25,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 28),
          _buildOtpField(l10n, theme),
          const SizedBox(height: 28),
          _buildActionButton(l10n),
          const SizedBox(height: 20),
          _buildSecondaryActions(l10n, theme),
        ],
      ),
    );
  }

  Widget _buildEmailField(AppLocalizations l10n) {
    return TextFormField(
      key: const ValueKey('email'),
      controller: _emailController,
      focusNode: _emailFocusNode,
      keyboardType: TextInputType.emailAddress,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        hintText: l10n.email,
        hintStyle: const TextStyle(color: _loginMuted, fontSize: 16),
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 12, right: 8),
          child: Icon(Icons.email_outlined, color: _loginMuted, size: 25),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 56),
        filled: true,
        fillColor: _loginSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: _loginBorder, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: _loginBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: _loginBlue, width: 2),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return l10n.pleaseEnterEmail;
        }
        final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
        if (!emailRegex.hasMatch(value)) {
          return l10n.pleaseEnterValidEmail;
        }
        return null;
      },
    );
  }

  Widget _buildOtpField(AppLocalizations l10n, ThemeData theme) {
    return Column(
      key: const ValueKey('otp'),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _loginSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _loginBorder, width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.alternate_email_rounded,
                color: const Color(0xFF35C4CC),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _loginMuted,
                      height: 1.45,
                    ),
                    children: [
                      TextSpan(text: '${l10n.otpSentTo} '),
                      TextSpan(
                        text: _email,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const TextSpan(text: '. '),
                      TextSpan(
                        text: l10n.wrongEmail,
                        style: TextStyle(
                          color: const Color(0xFF6E9FFF),
                          decoration: TextDecoration.underline,
                          decorationColor: const Color(0xFF6E9FFF),
                        ),
                        recognizer: _changeEmailRecognizer,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _OtpInputField(
          controller: _otpController,
          focusNode: _otpFocusNode,
          l10n: l10n,
        ),
      ],
    );
  }

  Widget _buildActionButton(AppLocalizations l10n) {
    return CustomButton(
      text: _showOtpField ? l10n.verifyCode : l10n.continueText,
      icon: Icon(
        _showOtpField
            ? Icons.verified_user_outlined
            : Icons.arrow_forward_rounded,
      ),
      height: 56,
      borderRadius: BorderRadius.circular(18),
      backgroundColor: _loginBlue,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      onPressed: _showOtpField ? _onVerifyOtp : _onContinue,
      isLoading: _isLoading,
      elevation: 0,
    );
  }

  Widget _buildOrDivider(ThemeData theme, AppLocalizations l10n) {
    return Row(
      children: [
        const Expanded(child: Divider(color: _loginBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _kDividerPadding),
          child: Text(
            l10n.orSignInWithEmail, // Localized
            style: theme.textTheme.bodySmall?.copyWith(
              color: _loginMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        const Expanded(child: Divider(color: _loginBorder)),
      ],
    );
  }

  Widget _buildSocialButtons(ThemeData theme, AppLocalizations l10n) {
    final isIOS = Platform.isIOS;
    if (!isIOS) {
      return SizedBox(
        height: 66,
        child: _GoogleSignInButton(
            isLoading: _isLoading, onPressed: _loginWithGoogle),
      );
    }
    return Row(children: [
      Expanded(
        child: SizedBox(
          height: 66,
          child: _AppleSignInButton(
              isLoading: _isLoading, onPressed: _loginWithApple),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: SizedBox(
          height: 66,
          child: _GoogleSignInButton(
              isLoading: _isLoading, onPressed: _loginWithGoogle),
        ),
      ),
    ]);
  }

  Widget _buildSecondaryActions(AppLocalizations l10n, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n.didNotReceiveCode,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: _loginMuted,
          ),
        ),
        SizedBox(width: 5),
        CustomButton(
          text: l10n.resend,
          fullWidth: false,
          height: 30,
          variant: CustomButtonVariant.outline,
          onPressed: _onResendCode,
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildTermsAndPolicy(AppLocalizations l10n, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: theme.textTheme.bodySmall?.copyWith(
            color: _loginMuted,
            height: 1.45,
            fontSize: 13,
          ),
          children: [
            TextSpan(text: l10n.byContinuingYouAgreeTo),
            const TextSpan(text: ' '),
            _buildLinkSpan(
              theme,
              text: l10n.termsOfService,
              url: 'https://x3vpn.com/terms',
            ),
            TextSpan(text: " ${l10n.and} "),
            _buildLinkSpan(
              theme,
              text: l10n.privacyPolicy,
              url: 'https://x3vpn.com/privacy',
            ),
          ],
        ),
      ),
    );
  }

  TextSpan _buildLinkSpan(ThemeData theme,
      {required String text, required String url}) {
    return TextSpan(
      text: text,
      style: TextStyle(
        color: Colors.white,
        decoration: TextDecoration.underline,
      ),
      recognizer:
          _linkRecognizers.putIfAbsent(url, () => TapGestureRecognizer())
            ..onTap = () {
              launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            },
    );
  }
}

class _AppleSignInButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;
  const _AppleSignInButton({required this.isLoading, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).signInWithAppleButton;
    final brandIndex = label.lastIndexOf(' ');
    return CustomButton(
      fullWidth: true,
      height: 66,
      onPressed: isLoading ? null : onPressed,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 12),
      elevation: 0,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.apple, size: 30, color: Colors.black),
          SizedBox(width: 8),
          _SocialButtonLabel(
            prefix: label.substring(0, brandIndex),
            brand: label.substring(brandIndex + 1),
            prefixColor: const Color(0xFF707077),
            brandColor: Colors.black,
          ),
        ],
      ),
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;
  const _GoogleSignInButton({required this.isLoading, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).signInWithGoogleButton;
    final brandIndex = label.lastIndexOf(' ');
    return CustomButton(
      fullWidth: true,
      height: 66,
      variant: CustomButtonVariant.outline,
      color: CustomButtonColor.secondary,
      onPressed: isLoading ? null : onPressed,
      foregroundColor: Colors.white,
      borderColor: const Color(0xFF83889A),
      backgroundColor: const Color(0xFF596078),
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset('assets/icon/ic_google.svg', width: 24, height: 24),
          SizedBox(width: 12),
          _SocialButtonLabel(
            prefix: label.substring(0, brandIndex),
            brand: label.substring(brandIndex + 1),
            prefixColor: const Color(0xFFE3E4EA),
            brandColor: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _SocialButtonLabel extends StatelessWidget {
  final String prefix;
  final String brand;
  final Color prefixColor;
  final Color brandColor;

  const _SocialButtonLabel({
    required this.prefix,
    required this.brand,
    required this.prefixColor,
    required this.brandColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(prefix,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: prefixColor,
                fontSize: 13,
                height: 1.1,
                fontFamily: 'GoogleSansFlex',
                fontWeight: FontWeight.w500)),
        Text(brand,
            style: TextStyle(
                color: brandColor,
                fontSize: 15,
                height: 1.1,
                fontFamily: 'GoogleSansFlex',
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _OtpInputField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final AppLocalizations l10n;

  const _OtpInputField({
    required this.controller,
    required this.focusNode,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      maxLength: 6,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: theme.textTheme.headlineMedium?.copyWith(
        letterSpacing: 24,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      decoration: InputDecoration(
        hintText: '------',
        hintStyle: theme.textTheme.headlineMedium?.copyWith(
          letterSpacing: 24,
          fontWeight: FontWeight.bold,
          color: _loginMuted.withValues(alpha: .55),
        ),
        counterText: '',
        filled: true,
        fillColor: _loginSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: _loginBorder, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: _loginBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: _loginBlue, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      ),
      validator: (value) {
        if (value == null || value.length != 6) {
          return l10n.pleaseEnterOtp;
        }
        return null;
      },
      textAlign: TextAlign.center,
    );
  }
}
