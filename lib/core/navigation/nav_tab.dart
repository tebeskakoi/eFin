import 'package:flutter/material.dart';

enum NavTab {
  funds(Icons.account_balance_rounded, 'Фонды');

  const NavTab(this.icon, this.label);

  final IconData icon;
  final String label;
}
