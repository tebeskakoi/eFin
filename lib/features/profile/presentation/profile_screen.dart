import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/features/user/data/active_user_provider.dart';
import 'package:fintuck/features/user/presentation/widgets/user_card.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final activeUserAsync = ref.watch(activeUserProvider);

    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s16,
        bottom: AppSpacing.s192,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          activeUserAsync.when(
            data: (userResult) {
              if (userResult.isFailure) return const SizedBox.shrink();
              final user = userResult.valueOrNull!;

              return UserCard(
                user,
                iconStatus: user.firebaseUid == null
                    ? Icons.cloud_off_rounded
                    : Icons.cloud_queue_rounded,
                status: user.firebaseUid == null
                    ? l10n.userStatusOffline
                    : l10n.userStatusSynced,
              );
            },
            error: (_, _) => const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
