import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/features/funds/data/funds_list_provider.dart';
import 'package:fintuck/features/funds/presentation/sheets/fund_sheet.dart';
import 'package:fintuck/features/funds/presentation/widgets/funds_grid.dart';
import 'package:fintuck/shared/widgets/layout/app_section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FundsScreen extends ConsumerWidget {
  const FundsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          AppSectionHeader(title: context.l10n.fundsActiveListTitle),
          fundsListAsync.when(
            data: (fundsResult) {
              if (fundsResult.isFailure) {
                debugPrint(fundsResult.errorOrNull.toString());
                return Text(context.l10n.commonLoadError);
              }
              final sorted = [...fundsResult.valueOrNull!]
                ..sort(
                  (a, b) =>
                      b.distributionPercent.compareTo(a.distributionPercent),
                );

              return FundsGrid(
                sorted,
                onTapCard: (fund) =>
                    context.showAppBottomSheet((_) => FundSheet(fund: fund)),
              );
            },
            error: (_, _) => Text(context.l10n.commonLoadError),
            loading: () => const CircularProgressIndicator(),
          ),
        ],
      ),
    );
  }
}
