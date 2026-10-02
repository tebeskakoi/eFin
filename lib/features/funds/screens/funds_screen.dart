import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/data/enricheds/enriched_fund.dart';
import 'package:efin/features/funds/data/funds_list_provider.dart';
import 'package:efin/features/funds/screens/fund_sheet.dart';
import 'package:efin/shared/widgets/funds_grid.dart';
import 'package:efin/shared/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'create_fund_sheet.dart';

class FundsScreen extends ConsumerStatefulWidget {
  const FundsScreen({super.key});

  @override
  ConsumerState<FundsScreen> createState() => _FundsScreenState();
}

class _FundsScreenState extends ConsumerState<FundsScreen> {
  @override
  Widget build(BuildContext context) {
    final fundsListAsync = ref.watch(fundsListProvider);

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: AppSpacing.s4,
        right: AppSpacing.s4,
        top: AppSpacing.s8,
        bottom: AppSpacing.s16 * 3
      ),
      child: Column(
        spacing: AppSpacing.s8,
        children: [
          SectionHeader(
            label: "Активные фонды",
            actions: [
              SizedBox(
                width: 48,
                height: 48,
                child: InkWell(
                  onTap: _showCreateFundSheet,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  focusColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  child: Center(
                    child: IconButton(
                      onPressed: _showCreateFundSheet,
                      icon: Icon(Icons.add_rounded),
                    ),
                  ),
                ),
              ),
            ],
          ),
          fundsListAsync.when(
            data: (funds) {
              funds.valueOrNull!.sort((a, b) => b.distributionPercent.compareTo(a.distributionPercent));

              return FundsGrid(funds: funds.valueOrNull!, onTapCard: (fund) => _showFundSheet(fund));
            },
            error: (e, _) => const Text('Ошибка загрузки'),
            loading: () => const CircularProgressIndicator(),
          )
        ],
      ),
    );
  }

  void _showCreateFundSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) => const CreateFundSheet(),
    );
  }

  void _showFundSheet(EnrichedFund fund) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      useRootNavigator: true,
      builder: (context) => FundSheet(fund: fund),
    );
  }
}
