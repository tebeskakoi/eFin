import '../analytics_event.dart';

class SyncStarted implements AnalyticsEvent {
  const SyncStarted();

  @override
  String get name => 'sync_started';

  @override
  Map<String, Object> get parameters => const {};
}

class SyncCompleted implements AnalyticsEvent {
  const SyncCompleted();

  @override
  String get name => 'sync_completed';

  @override
  Map<String, Object> get parameters => const {};
}
