abstract final class SecurityConstants {
  static const int pinLength = 6;

  static const int maxAttemptsBeforeBlock = 5;
  static const Duration baseBlockDuration = Duration(seconds: 30);
  static const Duration maxBlockDuration = Duration(minutes: 15);

  static const Duration lockGracePeriod = Duration(seconds: 60);
}
