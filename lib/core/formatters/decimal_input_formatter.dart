import 'package:flutter/services.dart';

abstract class DecimalInputFormatter extends TextInputFormatter {
  DecimalInputFormatter({
    required int maxIntegerDigits,
    required int fractionDigits,
  }) : assert(maxIntegerDigits > 0, 'maxIntegerDigits must be > 0'),
       assert(fractionDigits >= 0, 'fractionDigits must be >= 0'),
       _acceptedValue = RegExp(
         '^\\d{1,$maxIntegerDigits}(,\\d{0,$fractionDigits})?\$',
       );

  final RegExp _acceptedValue;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty || _acceptedValue.hasMatch(newValue.text)) {
      return newValue;
    }

    return oldValue;
  }
}
