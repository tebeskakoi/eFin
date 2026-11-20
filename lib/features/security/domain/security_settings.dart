class SecuritySettings {
  const SecuritySettings({
    this.hasPin = false,
    this.biometricEnabled = false,
    this.failedAttempts = 0,
    this.blockedUntil,
  });

  final bool hasPin;
  final bool biometricEnabled;
  final int failedAttempts;
  final DateTime? blockedUntil;

  SecuritySettings copyWith({
    bool? hasPin,
    bool? biometricEnabled,
    int? failedAttempts,
    DateTime? blockedUntil,
    bool clearBlockedUntil = false,
  }) {
    return SecuritySettings(
      hasPin: hasPin ?? this.hasPin,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      blockedUntil: clearBlockedUntil
          ? null
          : blockedUntil ?? this.blockedUntil,
    );
  }
}
