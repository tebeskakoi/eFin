import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/models/enriched_account.dart';
import 'package:fintuck/features/accounts/data/account_repository.dart';
import 'package:fintuck/features/workspaces/data/active_workspace_uuid_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final accountsListProvider = StreamProvider<Result<List<EnrichedAccount>>>((
  ref,
) async* {
  ref.watch(activeWorkspaceUuidProvider);
  final repo = ref.watch(accountRepositoryProvider);
  yield* repo.watchAll(fields: [AccountField.balance]);
});
