enum AppRoute {
  splash('/splash'),
  onboarding('/onboarding'),
  onboardingFunds('/onboarding-funds'),
  home('/home'),
  transactions('/transactions'),
  funds('/funds'),
  profile('/profile'),
  userProfile('/profile/user-profile'),
  security('/profile/security'),
  aboutApp('/profile/about');

  const AppRoute(this.path);
  final String path;
}
