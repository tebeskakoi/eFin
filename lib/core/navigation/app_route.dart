enum AppRoute {
  home('/home'),
  transactions('/transactions'),
  funds('/funds');

  const AppRoute(this.path);
  final String path;
}
