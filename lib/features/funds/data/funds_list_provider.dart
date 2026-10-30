import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/models/enriched_fund.dart';
import 'package:fintuck/features/funds/data/fund_repository.dart';
import 'package:fintuck/features/workspaces/data/active_workspace_uuid_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fundsListProvider = StreamProvider<Result<List<EnrichedFund>>>((
  ref,
) async* {
  ref.watch(activeWorkspaceUuidProvider);
  final repo = ref.watch(fundRepositoryProvider);
  yield* repo.watchAll(fields: [FundField.balance]);
});
