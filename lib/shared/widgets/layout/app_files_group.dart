import 'package:fintuck/shared/widgets/base/app_divider.dart';
import 'package:flutter/material.dart';

class AppSettingsGroup extends StatelessWidget {
  const AppSettingsGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < children.length; i++) ...[
          children[i],
          if (i < children.length - 1) const AppDivider(),
        ],
      ],
    );
  }
}
