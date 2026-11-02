enum AppRoute {
  splash('/splash'),
  onboarding('/onboarding'),
  onboardingFunds('/onboarding-funds'),
  home('/home'),
  transactions('/transactions'),
  funds('/funds'),
  profile('/profile'),
  userProfile('/profile/user-profile');

  const AppRoute(this.path);
  final String path;
}
