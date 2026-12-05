import 'analytics_event.dart';

export 'analytics_event.dart';
export 'events/auth_events.dart';
export 'events/onboarding_events.dart';
export 'events/security_events.dart';
export 'events/sync_events.dart';

abstract interface class Analytics {
  Future<void> track(AnalyticsEvent event);
}
