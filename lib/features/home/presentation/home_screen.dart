import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/accounts/presentation/widgets/accounts_carousel.dart';
import 'package:fintuck/features/transactions/data/total_balance_provider.dart';
import 'package:fintuck/features/transactions/data/transactions_list_provider.dart';
import 'package:fintuck/features/transactions/presentation/widgets/transaction_list_view.dart';
import 'package:fintuck/shared/widgets/base/app_icon_button.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/layout/app_section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(totalBalanceProvider);
    final transactionsListAsync = ref.watch(transactionsListProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.only(
            left: AppSpacing.s16,
            right: AppSpacing.s16,
            bottom: AppSpacing.s16,
            top: MediaQuery.paddingOf(context).top + AppSpacing.s16,
          ),
          decoration: BoxDecoration(
            color: context.colors.primary,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(AppRadii.lg),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AppText(
                context.l10n.homeNewYearGreeting,
                color: context.colors.onPrimary,
              ),
              balanceAsync.when(
                data: (balanceResult) {
                  if (balanceResult.isFailure) {
                    debugPrint(balanceResult.errorOrNull.toString());
                    return Text(
                      context.l10n.commonLoadError,
                      style: AppTypography.textBody.copyWith(
                        color: context.colors.onPrimary,
                      ),
                    );
                  }
                  return AppText(
                    '${NumberFormatting.format(balanceResult.valueOrNull!)} ₽',
                    style: AppTypography.numberDisplay,
                    color: context.colors.onPrimary,
                  );
                },
                error: (_, _) => Text(context.l10n.commonLoadError),
                loading: () => const CircularProgressIndicator(),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.s16),
                const AccountsCarousel(),
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.s16,
                    right: AppSpacing.s16,
                    bottom: AppSpacing.s192,
                    top: AppSpacing.s16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s8,
                    children: transactionsListAsync.when(
                      loading: () => [const CircularProgressIndicator()],
                      error: (_, _) => [AppText(context.l10n.commonLoadError)],
                      data: (transactionsResult) {
                        if (transactionsResult.isFailure) {
                          debugPrint(transactionsResult.errorOrNull.toString());
                          return [AppText(context.l10n.commonLoadError)];
                        }
                        final txs = transactionsResult.valueOrNull!;
                        if (txs.isEmpty) return [const SizedBox.shrink()];

                        return [
                          AppSectionHeader(
                            title: context.l10n.homeLastTransactionsTitle,
                            actions: [
                              AppIconButton(
                                onTap: () => context.go(AppRoute.transactions.path),
                                icon: Icons.east_rounded,
                                hasBackground: false,
                              ),
                            ],
                          ),
                          TransactionListView(transactions: txs.take(5).toList()),
                        ];
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
