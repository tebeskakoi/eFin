abstract interface class AnalyticsEvent {
  String get name;

  Map<String, Object> get parameters;
}
