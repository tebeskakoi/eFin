import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_images.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.primary,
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
