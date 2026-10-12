import 'package:efin/core/theme/tokens/app_spacing.dart';
import 'package:efin/features/funds/data/funds_list_provider.dart';
import 'package:efin/features/funds/presentation/sheets/fund_sheet.dart';
import 'package:efin/shared/widgets/base/app_icon_button.dart';
import 'package:efin/features/funds/presentation/widgets/funds_grid.dart';
import 'package:efin/shared/widgets/layout/app_section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sheets/create_fund_sheet.dart';

class FundsScreen extends ConsumerWidget {
  const FundsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fundsListAsync = ref.watch(fundsListProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s16,
        bottom: AppSpacing.s192
      ),
      child: Column(
        spacing: AppSpacing.s8,
        children: [
          AppSectionHeader(
            title: 'Активные фонды',
            actions: [
              AppIconButton(
                onTap: () => _showSheet(context, (_) => CreateFundSheet()),
                icon: Icons.add_rounded,
              ),
            ],
          ),
          fundsListAsync.when(
            data: (fundsResult) {
              if (fundsResult.isFailure) {
                debugPrint(fundsResult.errorOrNull.toString());
                return const Text('Ошибка загрузки');
              }
              final sorted = [...fundsResult.valueOrNull!]
                  ..sort((a, b) => b.distributionPercent.compareTo(a.distributionPercent));

              return FundsGrid(
                sorted,
                onTapCard: (fund) => _showSheet(context, (_) => FundSheet(fund: fund))
              );
            },
            error: (_, _) => const Text('Ошибка загрузки'),
            loading: () => const CircularProgressIndicator(),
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
