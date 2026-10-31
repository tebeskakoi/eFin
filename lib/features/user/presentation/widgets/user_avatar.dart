import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return Container(
      padding: EdgeInsets.all(size / 6),
      decoration: BoxDecoration(
        color: colors.primary,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person_rounded,
        size: size / 3 * 2,
        color: colors.textInverse,
      ),
    );
  }
}
