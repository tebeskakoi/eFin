import 'package:flutter/services.dart';

class RangeInputFormatter extends TextInputFormatter {
  RangeInputFormatter({
    this.min,
    this.max,
  }) : assert(
          min == null || max == null || min <= max,
          'min must be <= max',
        );

  final int? min;
  final int? max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final value = int.tryParse(newValue.text);
    if (value == null) return oldValue;

    if (min != null && value < min!) return oldValue;
    if (max != null && value > max!) return oldValue;

    return newValue;
  }
}
