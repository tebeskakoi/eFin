sealed class AppError implements Exception {
  @override
  String toString() => runtimeType.toString();
}

sealed class DomainError extends AppError {}

final class NoActiveWorkspace extends DomainError {}

final class FundNotFound extends DomainError {}

final class AccountNotFound extends DomainError {}

final class TransactionNotFound extends DomainError {}

final class ActiveUserNotFound extends DomainError {}

final class OfflineUserAlreadyExists extends DomainError {}

final class OnlineUserAlreadyExists extends DomainError {}

final class ActiveUserAlreadyExists extends DomainError {}

final class UserNotFound extends DomainError {}

final class WorkspacesNotFound extends DomainError {}

final class ActiveUserOffline extends DomainError {}

final class SessionAlreadyExists extends DomainError {}

final class CurrentSessionNotFound extends DomainError {}

final class InvalidTotalPercentage extends DomainError {}

final class RebalanceRequired extends DomainError {}

sealed class InfrastructureError extends AppError {}

final class DatabaseError extends InfrastructureError {}

final class AuthError extends InfrastructureError {}

sealed class ValidationError extends AppError {}

final class InvalidLimit extends ValidationError {}

final class InvalidOffset extends ValidationError {}

final class EmptyUserName extends ValidationError {}

final class UserNameTooLong extends ValidationError {}

final class NothingToUpdate extends ValidationError {}

final class EmptyFundName extends ValidationError {}

final class FundNameTooLong extends ValidationError {}

final class PercentageOutOfRange extends ValidationError {}

final class FundSetMismatch extends ValidationError {}

final class FundsAlreadyExist extends ValidationError {}

final class InvalidTransactionAmount extends ValidationError {}

final class TransactionAmountTooLarge extends ValidationError {}

final class EmptyFundDivision extends ValidationError {}

final class EmptyTransactionCounterparty extends ValidationError {}

final class TransactionCounterpartyTooLong extends ValidationError {}

final class EmptyTransactionCategory extends ValidationError {}

final class CategoryNameTooLong extends ValidationError {}

final class EmptyAccountName extends ValidationError {}

final class AccountNameTooLong extends ValidationError {}

final class AccountBankNameTooLong extends ValidationError {}

final class InvalidAccountInitialBalance extends ValidationError {}

final class AccountInitialBalanceTooLarge extends ValidationError {}
