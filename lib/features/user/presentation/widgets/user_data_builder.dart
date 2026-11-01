import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/sync/sync_providers.dart';
import 'package:fintuck/features/user/data/active_user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UserDataBuilder extends ConsumerWidget {
  const UserDataBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, User user, int pendingCount)
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeUserAsync = ref.watch(activeUserProvider);
    final pendingCountAsync = ref.watch(pendingOperationCountProvider);

    if (activeUserAsync.isLoading ||
        pendingCountAsync.isLoading ||
        activeUserAsync.hasError ||
        pendingCountAsync.hasError) {
      return const SizedBox.shrink();
    }

    final userResult = activeUserAsync.value!;
    if (userResult.isFailure) return const SizedBox.shrink();

    return builder(
      context,
      userResult.valueOrNull!,
      pendingCountAsync.value?.valueOrNull ?? 0,
    );
  }
}
