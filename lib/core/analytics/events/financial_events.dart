import 'package:fintuck/core/enums/transaction_type.dart';

import '../analytics_event.dart';

class AccountCreated implements AnalyticsEvent {
  const AccountCreated();

  @override
  String get name => 'account_created';

  @override
  Map<String, Object> get parameters => const {};
}

class AccountEdited implements AnalyticsEvent {
  const AccountEdited();

  @override
  String get name => 'account_edited';

  @override
  Map<String, Object> get parameters => const {};
}

class TransactionCreated implements AnalyticsEvent {
  const TransactionCreated({
    required this.transactionType,
    required this.fundsCount,
  });

  final TransactionType transactionType;
  final int fundsCount;

  @override
  String get name => 'transaction_created';

  @override
  Map<String, Object> get parameters => {
    'transaction_type': transactionType.name,
    'funds_count': fundsCount,
  };
}

class TransactionDeleted implements AnalyticsEvent {
  const TransactionDeleted();

  @override
  String get name => 'transaction_deleted';

  @override
  Map<String, Object> get parameters => const {};
}

class CategoryCreated implements AnalyticsEvent {
  const CategoryCreated();

  @override
  String get name => 'category_created';

  @override
  Map<String, Object> get parameters => const {};
}

class FundCreated implements AnalyticsEvent {
  const FundCreated();

  @override
  String get name => 'fund_created';

  @override
  Map<String, Object> get parameters => const {};
}

class FundEdited implements AnalyticsEvent {
  const FundEdited();

  @override
  String get name => 'fund_edited';

  @override
  Map<String, Object> get parameters => const {};
}
