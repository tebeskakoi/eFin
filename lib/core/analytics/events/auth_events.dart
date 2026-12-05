import '../analytics_event.dart';

enum AnalyticsAuthMethod { google, offline }

class AuthMethodChosen implements AnalyticsEvent {
  const AuthMethodChosen({required this.method});

  final AnalyticsAuthMethod method;

  @override
  String get name => 'auth_method_chosen';

  @override
  Map<String, Object> get parameters => {'method': method.name};
}

class UserRegistered implements AnalyticsEvent {
  const UserRegistered();

  @override
  String get name => 'user_registered';

  @override
  Map<String, Object> get parameters => const {};
}

class AuthSucceeded implements AnalyticsEvent {
  const AuthSucceeded();

  @override
  String get name => 'auth_succeeded';

  @override
  Map<String, Object> get parameters => const {};
}
