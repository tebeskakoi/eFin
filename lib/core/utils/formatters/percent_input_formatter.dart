import 'decimal_input_formatter.dart';

class PercentInputFormatter extends DecimalInputFormatter {
  PercentInputFormatter() : super(maxIntegerDigits: 3, fractionDigits: 2);
}
