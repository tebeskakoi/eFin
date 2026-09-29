import 'package:efin/core/enums/account_type.dart';
import 'package:isar/isar.dart';

part 'account.g.dart';

@collection
class Account {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: false)
  late String uuid;

  @Index()
  late String workspaceId;

  @Enumerated(EnumType.name)
  late AccountType type;

  late String name;

  String? iconCode;

  late String currencyCode;

  int initialBalance = 0;

  String? bankName;

  String? last4Digits;

  String? debtId;

  int? cashbackLimit;

  DateTime? archivedAt;

  late DateTime createdAt;

  late DateTime updatedAt;
}
