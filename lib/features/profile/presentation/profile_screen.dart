import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/features/auth/presentation/sheets/auth_sheet.dart';
import 'package:fintuck/features/user/presentation/widgets/user_card.dart';
import 'package:fintuck/features/user/presentation/widgets/user_data_builder.dart';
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        UserDataBuilder(
          builder: (_, user, pendingCount) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s8,
              children: [
                UserCard(
                  user,
                  pendingCount: pendingCount,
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
        ),
      ],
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
