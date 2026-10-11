import 'package:efin/core/utils/formatters/int_formatting.dart';
import 'package:efin/core/utils/parsers/string_to_scaled_int.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScaledDecimal', () {
    test('parses comma decimal input into hundredths', () {
      expect('12,34'.toScaledInt(), 1234);
      expect(' 1,01 '.toScaledInt(), 101);
      expect(''.toScaledInt(emptyValue: 0), 0);
    });

    test('enforces optional source-value bounds', () {
      expect('-0,01'.toScaledInt(), -1);
    });

    test('formats integer hundredths with two decimal places', () {
      expect(IntFormatting.format(1234), '12,34');
      expect(IntFormatting.format(100), '1,00');
    });
  });
}
