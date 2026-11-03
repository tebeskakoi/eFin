import 'package:fintuck/core/enums/onboarding_step.dart';
import 'package:fintuck/data/local/database.dart';

extension UserOnboardingX on User {
  Set<OnboardingStep> get completedOnboardingSet {
    if (completedOnboardings.isEmpty) return {};

    return completedOnboardings
        .split(',')
        .map((e) => OnboardingStep.values.where((v) => v.name == e).firstOrNull)
        .whereType<OnboardingStep>()
        .toSet();
  }

  bool hasCompletedOnboarding(OnboardingStep step) =>
      completedOnboardingSet.contains(step);
}
