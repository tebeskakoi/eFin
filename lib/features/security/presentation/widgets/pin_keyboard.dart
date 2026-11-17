import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/security/presentation/widgets/pin_keyboard_button.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:flutter/material.dart';

class PinKeyboard extends StatelessWidget {
  const PinKeyboard({
    super.key,
    required this.onDigit,
    this.onBackspace,
    this.leading,
    this.disabled = false,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback? onBackspace;
  final Widget? leading;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _row(['1', '2', '3']),
        _row(['4', '5', '6']),
        _row(['7', '8', '9']),
        _bottomRow(context),
      ],
    );
  }

  Widget _row(List<String> digits) {
    return Row(
      children: digits.map((d) => Expanded(child: _digitButton(d))).toList(),
    );
  }

  Widget _bottomRow(BuildContext context) {
    return Row(
      children: [
        Expanded(child: leading ?? const SizedBox.shrink()),
        Expanded(child: _digitButton('0')),
        Expanded(
          child: onBackspace != null
              ? PinKeyboardButton(
                  onPressed: disabled ? null : onBackspace,
                  child: const Icon(
                    Icons.backspace_outlined,
                    size: AppSizes.mIconSize,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _digitButton(String digit) {
    return PinKeyboardButton(
      onPressed: disabled ? null : () => onDigit(digit),
      child: AppText(digit, style: AppTypography.numberLarge),
    );
  }
}
