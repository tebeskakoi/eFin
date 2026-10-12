import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:flutter/material.dart';

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.onTap,
    required this.icon,
    this.hasBackground = true,
    this.backgroundColor,
    this.foregroundColor,
  });

  final VoidCallback onTap;
  final IconData icon;
  final bool hasBackground;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;
    return SizedBox(
      width: AppSizes.iconButtonTapSize,
      height: AppSizes.iconButtonTapSize,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        child: Center(
          child: IconButton(
            onPressed: onTap,
            icon: Icon(
              icon,
              size: 24,
              color: foregroundColor ?? colors.textPrimary,
            ),
            style: IconButton.styleFrom(
              backgroundColor: hasBackground
                  ? backgroundColor ?? colors.surfaceAction
                  : Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }
}
