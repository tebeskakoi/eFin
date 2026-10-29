import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_images.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return Scaffold(
      backgroundColor: colors.primary,
      body: Center(
        child: Image.asset(
          AppImages.appIconForeground,
          width: AppSizes.splashScreenAppIconSize,
          height: AppSizes.splashScreenAppIconSize,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
