import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/formatters/number_formatting.dart';
import 'package:fintuck/features/categories/domain/category_constants.dart';
import 'package:fintuck/features/transactions/domain/transaction_constants.dart';
import 'package:fintuck/l10n/app_localizations.dart';

String errorText(AppError error, AppLocalizations l10n) {
  return switch (error) {
    InvalidTransactionAmount() => l10n.transactionAmountTooSmallError(
      NumberFormatting.format(TransactionConstants.minAmount),
    ),
    TransactionAmountTooLarge() => l10n.transactionAmountTooLargeError(
      NumberFormatting.format(TransactionConstants.maxAmount),
    ),
    EmptyTransactionCounterparty() => l10n.transactionCounterpartyEmptyError,
    TransactionCounterpartyTooLong() =>
      l10n.transactionCounterpartyTooLongError(
        TransactionConstants.maxCounterpartyLength,
      ),
    EmptyTransactionCategory() => l10n.transactionCategoryEmptyError,
    CategoryNameTooLong() => l10n.categoryNameTooLongError(
      CategoryConstants.maxNameLength,
    ),
    _ => l10n.commonLoadError,
  };
}
