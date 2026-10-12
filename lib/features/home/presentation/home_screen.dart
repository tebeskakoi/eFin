import 'package:efin/core/navigation/app_route.dart';
import 'package:efin/core/theme/tokens/app_radii.dart';
import 'package:efin/core/theme/tokens/app_spacing.dart';
import 'package:efin/core/theme/tokens/app_typography.dart';
import 'package:efin/core/theme/theme_extensions.dart';
import 'package:efin/core/formatters/number_formatting.dart';
import 'package:efin/features/transactions/data/total_balance_provider.dart';
import 'package:efin/features/transactions/data/transactions_list_provider.dart';
import 'package:efin/shared/widgets/base/app_text.dart';
import 'package:efin/shared/widgets/layout/app_section_header.dart';
import 'package:efin/shared/widgets/base/app_icon_button.dart';
import 'package:efin/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    final balanceAsync = ref.watch(totalBalanceProvider);
    final transactionsListAsync = ref.watch(transactionsListProvider);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.only(
              left: AppSpacing.s16,
              right: AppSpacing.s16,
              bottom: AppSpacing.s32,
              top: MediaQuery.paddingOf(context).top + AppSpacing.s32,
            ),
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadii.lg)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText(
                  'Общий баланс',
                  style: AppTypography.textOverline,
                ),
                balanceAsync.when(
                  data: (balanceResult) {
                    if (balanceResult.isFailure) {
                      debugPrint(balanceResult.errorOrNull.toString());
                      return const Text('Ошибка загрузки');
                    }
                    return AppText(
                      '${NumberFormatting.format(balanceResult.valueOrNull!)} ₽',
                      style: AppTypography.numberDisplay,
                    );
                  },
                  error: (_, _) => const Text('Ошибка загрузки'),
                  loading: () => const CircularProgressIndicator(),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.s16,
              right: AppSpacing.s16,
              bottom: AppSpacing.s192,
              top: AppSpacing.s16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSectionHeader(
                  title: 'Последние операции',
                  actions: [
                    AppIconButton(
                      onTap: () => context.go(AppRoute.transactions.path),
                      icon: Icons.east_rounded,
                      hasBackground: false,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s8),
                transactionsListAsync.when(
                  data: (transactionsResult) {
                    if (transactionsResult.isFailure) {
                      debugPrint(transactionsResult.errorOrNull.toString());
                      return const Text('Ошибка загрузки');
                    }
                    final items = transactionsResult.valueOrNull!
                        .take(5).map(TransactionRow.new).toList();
                    return Column(spacing: AppSpacing.s8, children: items);
                  },
                  error: (_, _) => const Text('Ошибка загрузки'),
                  loading: () => const CircularProgressIndicator(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
