enum AppRoute {
  splash('/splash'),
  onboardingAuth('/onboarding-auth'),
  onboardingAccount('/onboarding-account'),
  onboardingFunds('/onboarding-funds'),
  home('/home'),
  transactions('/transactions'),
  createTransaction('/transactions/create'),
  funds('/funds'),
  profile('/profile'),
  userProfile('/profile/user-profile'),
  appearance('/profile/appearance'),
  security('/profile/security'),
  pinSetup('/profile/pin-setup'),
  aboutApp('/profile/about');

  const AppRoute(this.path);
  final String path;
}
