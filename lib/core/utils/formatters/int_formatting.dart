import 'dart:math';

extension IntFormatting on int {
  String format({
    int scale = 2,
    bool useGrouping = true,
  }) {
    final value = this;
    final absValue = value.abs();
    final sign = value < 0 ? '-' : '';

    final integerPart = absValue ~/ pow(10, scale);
    final decimals = absValue % pow(10, scale);

    if (!useGrouping) return '$sign$integerPart,${decimals.toString().padLeft(scale, '0')}';

    final integerStr = integerPart.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < integerStr.length; i++) {
      if (i > 0 && (integerStr.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(integerStr[i]);
    }

    if (scale == 0) return '$sign$buffer';
    return '$sign$buffer,${decimals.toString().padLeft(scale, '0')}';
  }
}
