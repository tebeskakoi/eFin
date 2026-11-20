enum SecurityStatus {
  initializing,
  disabled,
  setup,
  locked,
  verifying,
  biometricAuthenticating,
  unlocked,
  temporarilyBlocked,
  error,
}

class SecurityState {
  const SecurityState({
    required this.status,
    this.hasPin = false,
    this.biometricEnabled = false,
    this.failedAttempts = 0,
    this.blockedUntil,
    this.errorMessage,
  });

  final SecurityStatus status;
  final bool hasPin;
  final bool biometricEnabled;
  final int failedAttempts;
  final DateTime? blockedUntil;
  final String? errorMessage;

  bool get isLocked =>
      status == SecurityStatus.locked ||
      status == SecurityStatus.verifying ||
      status == SecurityStatus.biometricAuthenticating ||
      status == SecurityStatus.temporarilyBlocked;

  bool get isUnlocked => status == SecurityStatus.unlocked;

  bool get isInitialized =>
      status != SecurityStatus.initializing;

  SecurityState copyWith({
    SecurityStatus? status,
    bool? hasPin,
    bool? biometricEnabled,
    int? failedAttempts,
    DateTime? blockedUntil,
    String? errorMessage,
    bool clearBlockedUntil = false,
    bool clearError = false,
  }) {
    return SecurityState(
      status: status ?? this.status,
      hasPin: hasPin ?? this.hasPin,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      blockedUntil: clearBlockedUntil
          ? null
          : blockedUntil ?? this.blockedUntil,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  factory SecurityState.initial() {
    return const SecurityState(
      status: SecurityStatus.initializing,
    );
  }
}
