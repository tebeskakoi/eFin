import 'package:fintuck/core/navigation/app_route.dart';
import 'package:flutter/material.dart';

enum NavTab {
  home(Icons.home_rounded, AppRoute.home),
  transactions(Icons.sync_alt_rounded, AppRoute.transactions),
  funds(Icons.account_balance_rounded, AppRoute.funds),
  profile(Icons.person_rounded, AppRoute.profile);

  const NavTab(this.icon, this.route);

  final IconData icon;
  final AppRoute route;
}
