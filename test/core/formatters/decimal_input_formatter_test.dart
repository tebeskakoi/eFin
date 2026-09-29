import 'package:efin/core/utils/formatters/amount_input_formatter.dart';
import 'package:efin/core/utils/formatters/percent_input_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('decimal input formatters', () {
    test('amount accepts up to twelve integer digits and two decimals', () {
      final formatter = AmountInputFormatter();
      const oldValue = TextEditingValue(text: '123456789012,34');
      const acceptedValue = TextEditingValue(text: '123456789012,3');
      const rejectedValue = TextEditingValue(text: '1234567890123');

      expect(
        formatter.formatEditUpdate(oldValue, acceptedValue),
        acceptedValue,
      );
      expect(formatter.formatEditUpdate(oldValue, rejectedValue), oldValue);
    });

    test('percent rejects values with more than three integer digits', () {
      final formatter = PercentInputFormatter();
      const oldValue = TextEditingValue(text: '100,00');
      const rejectedValue = TextEditingValue(text: '1000');

      expect(formatter.formatEditUpdate(oldValue, rejectedValue), oldValue);
    });
  });
}
