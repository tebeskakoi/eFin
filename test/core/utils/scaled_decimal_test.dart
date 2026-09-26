import 'package:efin/core/utils/scaled_decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScaledDecimal', () {
    test('parses comma decimal input into hundredths', () {
      expect(ScaledDecimal.parse('12,34'), 1234);
      expect(ScaledDecimal.parse(' 1.01 '), 101);
      expect(ScaledDecimal.parse('', emptyValue: 0), 0);
    });

    test('enforces optional source-value bounds', () {
      expect(ScaledDecimal.parse('-0,01', minimum: 0), isNull);
      expect(ScaledDecimal.parse('100,01', maximum: 100), isNull);
    });

    test('formats integer hundredths with two decimal places', () {
      expect(ScaledDecimal.format(1234), '12,34');
      expect(ScaledDecimal.format(100), '1,00');
    });
  });
}
