import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/formatters/number_formatting.dart';
import 'package:efin/features/funds/domain/fund_constants.dart';
import 'package:efin/l10n/app_localizations.dart';

String errorText(AppError error, AppLocalizations l10n) {
  return switch (error) {
    EmptyFundName() => l10n.fundNameEmptyError,
    FundNameTooLong() => l10n.fundNameTooLongError(
        FundConstants.maxNameLength,
      ),
    PercentageOutOfRange() => l10n.fundPercentRangeError(
        NumberFormatting.format(FundConstants.minPercent),
        NumberFormatting.format(FundConstants.maxPercent),
      ),
    _ => l10n.commonLoadError,
  };
}
