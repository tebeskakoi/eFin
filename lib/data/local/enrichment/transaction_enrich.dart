class TransactionEnrich {
  final bool categoryName;
  final bool fundsName;

  const TransactionEnrich({
    this.categoryName = false,
    this.fundsName = false,
  });

  static const none = TransactionEnrich();
  static const full = TransactionEnrich(categoryName: true, fundsName: true);
}
