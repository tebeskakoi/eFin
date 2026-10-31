import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/data/sync/sync_providers.dart';
import 'package:fintuck/features/auth/presentation/sheets/auth_sheet.dart';
import 'package:fintuck/features/user/data/active_user_provider.dart';
import 'package:fintuck/features/user/presentation/widgets/user_card.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final activeUserAsync = ref.watch(activeUserProvider);
    final pendingOperationCountAsync = ref.watch(pendingOperationCountProvider);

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
        spacing: AppSpacing.s16,
        children: [
          activeUserAsync.when(
            data: (userResult) {
              if (userResult.isFailure) return const SizedBox.shrink();
              final user = userResult.valueOrNull!;

              final countResult = pendingOperationCountAsync.value;
              if (countResult == null || countResult.isFailure) {
                return const SizedBox.shrink();
              }
              final count = countResult.valueOrNull!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s8,
                children: [
                  UserCard(
                    user,
                    pendingCount: count,
                    onTap: () => context.go(AppRoute.userProfile.path),
                  ),
                  if (user.firebaseUid == null)
                    AppButton(
                      l10n.profileAuthButton,
                      () => _showSheet(context, (_) => const AuthSheet()),
                    ),
                ],
              );
            },
            error: (_, _) => const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  void _showSheet(BuildContext context, WidgetBuilder builder) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: builder,
    );
  }
}
