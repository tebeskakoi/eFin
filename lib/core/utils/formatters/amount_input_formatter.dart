import 'decimal_input_formatter.dart';

class AmountInputFormatter extends DecimalInputFormatter {
  AmountInputFormatter() : super(maxIntegerDigits: 12, fractionDigits: 2);
}
