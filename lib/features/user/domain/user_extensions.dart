import 'package:fintuck/data/local/database.dart';

extension UserOnboardingX on User {
  Set<String> get completedOnboardingSet {
    if (completedOnboardings.isEmpty) return {};
    return completedOnboardings.split(',').toSet();
  }

  bool hasCompletedOnboarding(String key) =>
      completedOnboardingSet.contains(key);
}
