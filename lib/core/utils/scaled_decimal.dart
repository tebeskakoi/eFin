/// Converts user-facing decimal values to and from integer hundredths.
///
/// Monetary amounts and fund percentages are stored as integer hundredths. The
/// conversion lives in one place so their parsing and focus-loss formatting do
/// not drift apart.
abstract final class ScaledDecimal {
  static const scale = 100;

  static int? parse(
    String input, {
    int? emptyValue,
    double? minimum,
    double? maximum,
  }) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return emptyValue;

    final value = double.tryParse(trimmed.replaceAll(',', '.'));
    if (value == null ||
        (minimum != null && value < minimum) ||
        (maximum != null && value > maximum)) {
      return null;
    }

    return (value * scale).round();
  }

  static String format(int value) {
    final integerPart = value ~/ scale;
    final fractionalPart = value % scale;
    return '$integerPart,${fractionalPart.toString().padLeft(2, '0')}';
  }
}
