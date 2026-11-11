enum TransactionType {
  income(sign: 1, affectsStats: true),
  expense(sign: -1, affectsStats: true),
  initial(sign: 1, affectsStats: false);

  const TransactionType({required this.sign, required this.affectsStats});

  final int sign;
  final bool affectsStats;
}
