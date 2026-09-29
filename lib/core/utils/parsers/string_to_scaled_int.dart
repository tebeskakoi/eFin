extension StringToScaledInt on String {
  int? toScaledInt({
    int? emptyValue,
    int scale = 2,
  }) {
    final input = this;
    final trimmed = input.trim();
    if (trimmed.isEmpty) return emptyValue;

    final sign = trimmed[0] == '-' ? '-' : '';
    final abs = trimmed.replaceAll('-', '');

    final parts = abs.split(',');
    if (parts.length > 2) return null;

    final integerPart = int.tryParse(parts[0]);
    if (integerPart == null) return null;

    final fractionStr = parts.length == 2 ? parts[1] : '';
    final fraction = fractionStr.padRight(scale, '0').substring(0, scale);

    return int.tryParse('$sign$integerPart$fraction');
  }
}
