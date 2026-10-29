import 'package:fintuck/l10n/app_localizations.dart';

abstract final class FundSeeds {
  static List<({String name, int percent})> all(AppLocalizations l10n) => [
    (name: l10n.fundSeedHousing, percent: 2500),
    (name: l10n.fundSeedProducts, percent: 2000),
    (name: l10n.fundSeedTransport, percent: 1000),
    (name: l10n.fundSeedEntertainment, percent: 1500),
    (name: l10n.fundSeedHealth, percent: 500),
    (name: l10n.fundSeedClothes, percent: 500),
    (name: l10n.fundSeedSavings, percent: 2000),
  ];
}
