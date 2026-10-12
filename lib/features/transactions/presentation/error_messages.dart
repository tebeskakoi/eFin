import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/formatters/number_formatting.dart';
import 'package:efin/features/transactions/domain/transaction_constants.dart';
import 'package:efin/l10n/app_localizations.dart';

String errorText(AppError error, AppLocalizations l10n) {
  return switch (error) {
    InvalidTransactionAmount() => l10n.transactionAmountTooSmallError(
        NumberFormatting.format(TransactionConstants.minAmount),
      ),
    TransactionAmountTooLarge() => l10n.transactionAmountTooLargeError(
        NumberFormatting.format(TransactionConstants.maxAmount),
      ),
    EmptyTransactionCounterparty() => l10n.transactionCounterpartyEmptyError,
    TransactionCounterpartyTooLong() => l10n.transactionCounterpartyTooLongError(
        TransactionConstants.maxCounterpartyLength,
      ),
    EmptyTransactionCategory() => l10n.transactionCategoryEmptyError,
    CategoryNameTooLong() => l10n.categoryNameTooLongError(
        TransactionConstants.maxCategoryLength,
      ),
    _ => l10n.commonLoadError,
  };
}
