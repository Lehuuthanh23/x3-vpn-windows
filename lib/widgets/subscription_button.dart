import 'package:flutter/material.dart';
import 'package:x3vpn/core/localization/l10n.dart';
import 'package:x3vpn/widgets/custom_button.dart';

class SubscriptionButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final String? loadingText;
  final String? normalText;

  const SubscriptionButton({
    Key? key,
    required this.onPressed,
    this.isLoading = false,
    this.loadingText,
    this.normalText,
  }) : super(key: key);

  @override
  State<SubscriptionButton> createState() => _SubscriptionButtonState();
}

class _SubscriptionButtonState extends State<SubscriptionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant SubscriptionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoading != widget.isLoading) {
      if (widget.isLoading) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final isLoading = widget.isLoading;
    final text = isLoading
        ? (widget.loadingText ?? l10n.processingPayment)
        : (widget.normalText ?? l10n.startSubscription);

    return CustomButton(
      text: text,
      fullWidth: true,
      height: 54,
      isLoading: false,
      backgroundColor: const Color(0xFF4169E1),
      icon: isLoading
          ? RotationTransition(
              turns: _animation,
              child: const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            )
          : const Icon(Icons.workspace_premium_rounded, size: 24),
      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      onPressed: isLoading ? null : widget.onPressed,
      borderRadius: BorderRadius.circular(16),
      elevation: 4,
    );
  }
}
