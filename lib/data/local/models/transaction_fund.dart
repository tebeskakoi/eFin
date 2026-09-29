import 'package:isar/isar.dart';

part 'transaction_fund.g.dart';

@collection
class TransactionFund {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  @Index()
  late String transactionId;

  @Index()
  late String fundId;

  late int amount;

  late DateTime createdAt;

  late DateTime updatedAt;
}
