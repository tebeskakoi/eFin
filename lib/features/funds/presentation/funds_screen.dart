import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/features/funds/data/funds_list_provider.dart';
import 'package:fintuck/features/funds/presentation/sheets/fund_sheet.dart';
import 'package:fintuck/features/funds/presentation/widgets/funds_grid.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_icon_button.dart';
import 'package:fintuck/shared/widgets/layout/app_section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sheets/create_fund_sheet.dart';

class FundsScreen extends ConsumerWidget {
  const FundsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fundsListAsync = ref.watch(fundsListProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s16,
        bottom: AppSpacing.s192,
      ),
      child: Column(
        spacing: AppSpacing.s8,
        children: [
          AppSectionHeader(
            title: l10n.fundsActiveListTitle,
            actions: [
              AppIconButton(
                onTap: () =>
                    _showSheet(context, (_) => const CreateFundSheet()),
                icon: Icons.add_rounded,
              ),
            ],
          ),
          fundsListAsync.when(
            data: (fundsResult) {
              if (fundsResult.isFailure) {
                debugPrint(fundsResult.errorOrNull.toString());
                return Text(l10n.commonLoadError);
              }
              final sorted = [...fundsResult.valueOrNull!]
                ..sort(
                  (a, b) =>
                      b.distributionPercent.compareTo(a.distributionPercent),
                );

              return FundsGrid(
                sorted,
                onTapCard: (fund) =>
                    _showSheet(context, (_) => FundSheet(fund: fund)),
              );
            },
            error: (_, _) => Text(l10n.commonLoadError),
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
