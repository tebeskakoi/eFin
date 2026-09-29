enum TransactionType {
  income(sign: 1),
  expense(sign: -1);

  const TransactionType({required this.sign});

  final int sign;
}
