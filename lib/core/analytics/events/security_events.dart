import '../analytics_event.dart';

class AppLockPinEnabled implements AnalyticsEvent {
  const AppLockPinEnabled();

  @override
  String get name => 'app_lock_pin_enabled';

  @override
  Map<String, Object> get parameters => const {};
}

class AppLockBiometricEnabled implements AnalyticsEvent {
  const AppLockBiometricEnabled();

  @override
  String get name => 'app_lock_biometric_enabled';

  @override
  Map<String, Object> get parameters => const {};
}
