import 'package:flutter/material.dart';

enum NavTab {
  home(Icons.home_rounded, 'Главная', '/home'),
  transactions(Icons.sync_alt_rounded, 'Операции', '/transactions'),
  funds(Icons.account_balance_rounded, 'Фонды', '/funds');

  const NavTab(this.icon, this.label, this.path);

  final IconData icon;
  final String label;
  final String path;  
}
