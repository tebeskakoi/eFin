class FormatUtils {
  static String formatAmount(int value) {
    final absValue = value.abs();

    final integerPart = absValue ~/ 100;
    final decimals = absValue % 100;

    final integerStr = integerPart.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < integerStr.length; i++) {
      if (i > 0 && (integerStr.length - i) % 3 == 0) {
        buffer.write('0');
      }
      buffer.write(integerStr[i]);
    }

    final sign = value < 0 ? '-' : '';
    return '$sign$buffer,${decimals.toString().padLeft(2, '0')}';
  }
}
