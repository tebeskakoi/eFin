import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/security/presentation/widgets/pin_dots.dart';
import 'package:fintuck/features/security/presentation/widgets/pin_keyboard.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PinInputController {
  PinInputViewState? _state;

  Future<void> playError([String? message]) async {
    await _state?.playError(message);
  }

  void playSuccess() => _state?.playSuccess();

  void reset() => _state?.reset();
}

class PinInputView extends StatefulWidget {
  const PinInputView({
    super.key,
    required this.onCompleted,
    this.leading,
    this.hint,
    this.disabled = false,
  });

  final void Function(String pin, PinInputController controller) onCompleted;
  final Widget? leading;
  final Widget? hint;
  final bool disabled;

  @override
  State<PinInputView> createState() => PinInputViewState();
}

class PinInputViewState extends State<PinInputView>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  String? _errorMessage;
  bool _isSuccess = false;
  bool _isError = false;
  bool _isProcessing = false;

  late final PinInputController _controller;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = PinInputController().._state = this;
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _shakeAnimation =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween(begin: 0.0, end: -AppSizes.pinShakeOffsetL),
            weight: 1,
          ),
          TweenSequenceItem(
            tween: Tween(
              begin: -AppSizes.pinShakeOffsetL,
              end: AppSizes.pinShakeOffsetL,
            ),
            weight: 2,
          ),
          TweenSequenceItem(
            tween: Tween(
              begin: AppSizes.pinShakeOffsetL,
              end: -AppSizes.pinShakeOffsetM,
            ),
            weight: 2,
          ),
          TweenSequenceItem(
            tween: Tween(
              begin: -AppSizes.pinShakeOffsetM,
              end: AppSizes.pinShakeOffsetM,
            ),
            weight: 2,
          ),
          TweenSequenceItem(
            tween: Tween(
              begin: AppSizes.pinShakeOffsetM,
              end: -AppSizes.pinShakeOffsetS,
            ),
            weight: 1,
          ),
          TweenSequenceItem(
            tween: Tween(begin: -AppSizes.pinShakeOffsetS, end: 0.0),
            weight: 1,
          ),
        ]).animate(
          CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut),
        );
  }

  @override
  void dispose() {
    _controller._state = null;
    _shakeController.dispose();
    super.dispose();
  }

  bool get _isInputBlocked =>
      widget.disabled || _isProcessing || _isSuccess || _isError;

  void _onDigit(String digit) {
    if (_isInputBlocked) return;
    if (_pin.length >= 6) return;

    HapticFeedback.lightImpact();
    setState(() {
      _errorMessage = null;
      _pin += digit;
    });

    if (_pin.length == 6) {
      _isProcessing = true;
      widget.onCompleted(_pin, _controller);
    }
  }

  void _onBackspace() {
    if (_isInputBlocked) return;
    if (_pin.isEmpty) return;

    HapticFeedback.selectionClick();
    setState(() {
      _errorMessage = null;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> playError([String? message]) async {
    if (!mounted) return;
    _isProcessing = false;
    HapticFeedback.heavyImpact();
    setState(() {
      _isError = true;
      _errorMessage = message;
    });

    await _shakeController.forward(from: 0);

    if (!mounted) return;
    setState(() {
      _pin = '';
      _isError = false;
    });
    _shakeController.reset();
  }

  void playSuccess() {
    if (!mounted) return;
    _isProcessing = false;
    HapticFeedback.mediumImpact();
    setState(() {
      _isSuccess = true;
      _errorMessage = null;
    });
  }

  void reset() {
    if (!mounted) return;
    _shakeController.reset();
    setState(() {
      _pin = '';
      _errorMessage = null;
      _isSuccess = false;
      _isError = false;
      _isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _shakeAnimation,
          builder: (_, child) => Transform.translate(
            offset: Offset(_shakeAnimation.value, 0),
            child: child,
          ),
          child: SizedBox(
            height: AppSizes.pinDotsHeight,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _isSuccess
                    ? const _SuccessCheckmark()
                    : PinDots(total: 6, filled: _pin.length, isError: _isError),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        SizedBox(
          height: AppSizes.pinMessageHeight,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _buildMessage(context),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s96),
        PinKeyboard(
          onDigit: _onDigit,
          onBackspace: _pin.isEmpty ? null : _onBackspace,
          leading: widget.leading,
          disabled: _isInputBlocked,
        ),
      ],
    );
  }

  Widget _buildMessage(BuildContext context) {
    final msgColor = context.colors.negative;

    if (_errorMessage != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s8,
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: msgColor,
            size: AppSizes.xsIconSize,
          ),
          AppText(
            _errorMessage!,
            style: AppTypography.textBodySmall,
            color: msgColor,
          ),
        ],
      );
    }

    return widget.hint ?? const SizedBox.shrink();
  }
}

class _SuccessCheckmark extends StatelessWidget {
  const _SuccessCheckmark();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 400),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (_, value, child) => Transform.scale(scale: value, child: child),
      child: Container(
        width: AppSizes.pinSuccessCheckmarkSize,
        height: AppSizes.pinSuccessCheckmarkSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.primary.withValues(alpha: 0.15),
          border: Border.all(
            color: colors.primary,
            width: AppSizes.pinSuccessCheckmarkBorder,
          ),
        ),
        child: Icon(Icons.check_rounded, color: colors.primary),
      ),
    );
  }
}
