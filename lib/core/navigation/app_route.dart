enum AppRoute {
  onboarding('/onboarding'),
  home('/home'),
  transactions('/transactions'),
  funds('/funds'),
  profile('/profile');

  const AppRoute(this.path);
  final String path;
}
