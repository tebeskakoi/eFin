import '../analytics_event.dart';

class OnboardingStarted implements AnalyticsEvent {
  const OnboardingStarted();

  @override
  String get name => 'onboarding_started';

  @override
  Map<String, Object> get parameters => const {};
}

class OnboardingCompleted implements AnalyticsEvent {
  const OnboardingCompleted();

  @override
  String get name => 'onboarding_completed';

  @override
  Map<String, Object> get parameters => const {};
}
