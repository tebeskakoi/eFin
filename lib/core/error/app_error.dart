import 'package:efin/core/formatters/number_formatting.dart';
import 'package:efin/features/funds/domain/fund_constants.dart';
import 'package:efin/features/transactions/domain/transaction_constants.dart';

sealed class AppError implements Exception {
  String get message => toString();

  @override
  String toString() => runtimeType.toString();
}


sealed class DomainError extends AppError {}

final class NoActiveWorkspace extends DomainError {}

final class FundNotFound extends DomainError {}

final class AccountNotFound extends DomainError {}

final class TransactionNotFound extends DomainError {}

final class CurrentUserNotFound extends DomainError {}

final class UserAlreadyExists extends DomainError {}

final class InvalidTotalPercentage extends DomainError {}

final class RebalanceRequired extends DomainError {}


sealed class InfrastructureError extends AppError {}

final class DatabaseError extends InfrastructureError {}


sealed class ValidationError extends AppError {}

final class InvalidLimit extends ValidationError {}

final class InvalidOffset extends ValidationError {}

final class NothingToUpdate extends ValidationError {}

final class EmptyFundName extends ValidationError {
  @override
  String get message => 'Введите название фонда';
}

final class FundNameTooLong extends ValidationError {
  @override
  String get message =>
      'Название фонда должно содержать не больше ${FundConstants.maxNameLength} символов';
}

final class PercentageOutOfRange extends ValidationError {
  @override
  String get message =>
      'Введите процент от ${NumberFormatting.format(FundConstants.minPercent)}% до ${NumberFormatting.format(FundConstants.maxPercent)}%';
}

final class FundSetMismatch extends ValidationError {}

final class FundsAlreadyExist extends ValidationError {}

final class InvalidTransactionAmount extends ValidationError {
  @override
  String get message => 'Сумма транзакции должна быть больше ${NumberFormatting.format(TransactionConstants.minAmount)}';
}

final class TransactionAmountTooLarge extends ValidationError {
  @override
  String get message => 'Сумма транзакции должна быть не больше ${NumberFormatting.format(TransactionConstants.maxAmount)}';
}

final class EmptyFundDivision extends ValidationError {}

final class EmptyTransactionCounterparty extends ValidationError {
  @override
  String get message => 'Введите контрагента транзакции';
}

final class TransactionCounterpartyTooLong extends ValidationError {
  @override
  String get message =>
      'Имя контрагента транзакции должно быть не больше ${TransactionConstants.maxCategoryLength} символов';
}

final class EmptyTransactionCategory extends ValidationError {
  @override
  String get message => 'Введите категорию транзакции';
}

final class CategoryNameTooLong extends ValidationError {
  @override
  String get message =>
      'Имя категории должно быть не больше ${TransactionConstants.maxCategoryLength} символов';
}
