import 'package:fintuck/core/navigation/nav_tab.dart';
import 'package:fintuck/l10n/app_localizations.dart';

extension NavTabX on NavTab {
  String label(AppLocalizations l10n) {
    return switch (this) {
      NavTab.home => l10n.navHome,
      NavTab.transactions => l10n.navTransactions,
      NavTab.funds => l10n.navFunds,
      NavTab.profile => l10n.navProfile,
    };
  }
}
