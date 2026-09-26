import 'dart:math';

import 'package:efin/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Provides the shared sizing, keyboard handling, and focus behavior of forms
/// displayed in a modal bottom sheet.
class ModalFormSheet extends StatelessWidget {
  const ModalFormSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final maxHeight = mediaQuery.size.height * 0.85;
    final bottomInset = max(0.0, mediaQuery.viewInsets.bottom - AppSpacing.s4);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.only(
            left: AppSpacing.s4,
            right: AppSpacing.s4,
            bottom: AppSpacing.s8,
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: child,
          ),
        ),
      ),
    );
  }
}
