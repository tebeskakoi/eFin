import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppAnalytics {
  AppAnalytics(this._analytics);

  final FirebaseAnalytics _analytics;

  Future<void> logOnboardingStarted() =>
      _analytics.logEvent(name: 'onboarding_started');
  Future<void> logOnboardingCompleted() =>
      _analytics.logEvent(name: 'onboarding_completed');

  Future<void> logAuthMethodChosen(String method) => _analytics.logEvent(
    name: 'auth_method_chosen',
    parameters: {'method': method},
  );

  Future<void> logTransactionCreated({
    required String type,
    required int fundsCount,
  }) => _analytics.logEvent(
    name: 'transaction_created',
    parameters: {'type': type, 'funds_count': fundsCount},
  );
  Future<void> logTransactionDeleted() =>
      _analytics.logEvent(name: 'transaction_deleted');

  Future<void> logFundCreated() => _analytics.logEvent(name: 'fund_created');
  Future<void> logFundEdited() => _analytics.logEvent(name: 'fund_edited');

  Future<void> logSyncFailed(String reason) =>
      _analytics.logEvent(name: 'sync_failed', parameters: {'reason': reason});
}

final analyticsProvider = Provider<AppAnalytics>((ref) {
  return AppAnalytics(FirebaseAnalytics.instance);
});
