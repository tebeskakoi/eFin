import 'package:efin/core/enums/transaction_type.dart';
import 'package:isar/isar.dart';

part 'transaction.g.dart';

@collection
class Transaction {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  @Index()
  late String workspaceId;

  @Enumerated(EnumType.name)
  @Index()
  late TransactionType type;

  late int amount;

  late String currencyCode;

  @Index()
  String? accountId;

  String? transferAccountId;

  @Index()
  String? categoryId;

  @Index()
  late DateTime date;

  @Index()
  String? counterparty;

  String? comment;

  String? cashbackRuleId;

  int? cashbackAmount;

  @Index()
  String? debtId;

  String? regularTransactionId;

  String? mediaId;

  String? refundOfId;

  @Index()
  bool isExcludedFromStats = false;

  @ignore
  String? categoryName;

  @ignore
  List<String>? fundsName;

  late DateTime createdAt;

  late DateTime updatedAt;
}
