import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:flutter/material.dart';

class PinKeyboardButton extends StatefulWidget {
  const PinKeyboardButton({
    super.key,
    required this.child,
    this.onPressed,
  });

  final Widget child;
  final VoidCallback? onPressed;

  @override
  State<PinKeyboardButton> createState() => _PinKeyboardButtonState();
}

class _PinKeyboardButtonState extends State<PinKeyboardButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  bool get _isInteractive => widget.onPressed != null;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pulse() async {
    await _controller.forward(from: 0);
    if (!mounted) return;
    await _controller.reverse();
  }

  void _onTap() {
    if (!_isInteractive) return;
    widget.onPressed!();
    _pulse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _scale,
        child: SizedBox(
          height: AppSizes.pinKeyboardKeyHeight,
          child: Center(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: _isInteractive ? 1.0 : 0.3,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
