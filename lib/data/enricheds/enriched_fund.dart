import 'package:efin/data/local/database.dart';

class EnrichedFund extends Fund {
  final int balance;

  EnrichedFund(Fund fund, {
    this.balance = 0,
  }) : super(
    uuid: fund.uuid,
    workspaceUuid: fund.workspaceUuid,
    name: fund.name,
    description: fund.description,
    iconCode: fund.iconCode,
    distributionPercent: fund.distributionPercent,
    archivedAt: fund.archivedAt,
    createdAt: fund.createdAt,
    updatedAt: fund.updatedAt,
  );
}
