import 'package:efin/core/navigation/app_route.dart';
import 'package:flutter/material.dart';

enum NavTab {
  home(Icons.home_rounded, 'Главная', AppRoute.home),
  transactions(Icons.sync_alt_rounded, 'Операции', AppRoute.transactions),
  funds(Icons.account_balance_rounded, 'Фонды', AppRoute.funds);

  const NavTab(this.icon, this.label, this.route);

  final IconData icon;
  final String label;
  final AppRoute route;
}
