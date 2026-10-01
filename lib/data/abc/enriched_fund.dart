import 'package:efin/data/local/database.dart';

class EnrichedFund extends Fund {
  final Fund fund;
  final int? balance;

  EnrichedFund({
    required this.fund,
    this.balance,
  }) : super(
    uuid: fund.uuid,
    workspaceId: fund.workspaceId,
    name: fund.name,
    description: fund.description,
    iconCode: fund.iconCode,
    distributionPercent: fund.distributionPercent,
    archivedAt: fund.archivedAt,
    createdAt: fund.createdAt,
    updatedAt: fund.updatedAt,
  );
}
