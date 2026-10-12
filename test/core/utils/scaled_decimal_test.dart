import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/parsers/scaled_int_parser.dart';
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
      expect(NumberFormatting.format(1234), '12,34');
      expect(NumberFormatting.format(100), '1,00');
    });
  });
}
