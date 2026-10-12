import 'dart:math';

import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/shared/widgets/layout/app_drag_handle.dart';
import 'package:flutter/material.dart';

class ModalFormSheet extends StatelessWidget {
  const ModalFormSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.only(
      left: AppSpacing.s16,
      right: AppSpacing.s16,
      bottom: AppSpacing.s32,
    ),
    this.showDragHandle = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool showDragHandle;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final maxHeight = mediaQuery.size.height * 0.9;
    final bottomInset = max(0.0, mediaQuery.viewInsets.bottom - AppSpacing.s16);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          width: double.infinity,
          padding: padding,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showDragHandle) const AppDragHandle(),
                Flexible(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
