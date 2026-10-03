sealed class AppError implements Exception {
  const AppError();

  @override
  String toString() => runtimeType.toString();
}


sealed class DomainError extends AppError {
  const DomainError();
}

final class NoActiveWorkspace extends DomainError {
  const NoActiveWorkspace();
}

final class FundNotFound extends DomainError {
  const FundNotFound();
}

final class AccountNotFound extends DomainError {
  const AccountNotFound();
}

final class TransactionNotFound extends DomainError {
  const TransactionNotFound();
}

final class CurrentUserNotFound extends DomainError {
  const CurrentUserNotFound();
}

final class UserAlreadyExists extends DomainError {
  const UserAlreadyExists();
}

final class InvalidTotalPercentage extends DomainError {
  const InvalidTotalPercentage();
}

final class RebalanceRequired extends DomainError {
  const RebalanceRequired();
}


sealed class InfrastructureError extends AppError {
  const InfrastructureError();
}

final class DatabaseError extends InfrastructureError {
  const DatabaseError();
}


sealed class ValidationError extends AppError {
  const ValidationError();
}

final class InvalidLimit extends ValidationError {
  const InvalidLimit();
}

final class InvalidOffset extends ValidationError {
  const InvalidOffset();
}

final class NothingToUpdate extends ValidationError {
  const NothingToUpdate();
}

final class EmptyFundName extends ValidationError {
  const EmptyFundName();
}

final class FundNameTooLong extends ValidationError {
  const FundNameTooLong();
}

final class PercentageOutOfRange extends ValidationError {
  const PercentageOutOfRange();
}

final class FundSetMismatch extends ValidationError {
  const FundSetMismatch();
}

final class FundsAlreadyExist extends ValidationError {
  const FundsAlreadyExist();
}

final class InvalidTransactionAmount extends ValidationError {
  const InvalidTransactionAmount();
}

final class TransactionAmountTooLarge extends ValidationError {
  const TransactionAmountTooLarge();
}

final class EmptyFundDivision extends ValidationError {
  const EmptyFundDivision();
}

final class EmptyTransactionCounterparty extends ValidationError {
  const EmptyTransactionCounterparty();
}

final class TransactionCounterpartyTooLong extends ValidationError {
  const TransactionCounterpartyTooLong();
}

final class EmptyTransactionCategory extends ValidationError {
  const EmptyTransactionCategory();
}

final class CategoryNameTooLong extends ValidationError {
  const CategoryNameTooLong();
}

final class EmptyAccountName extends ValidationError {
  const EmptyAccountName();
}
