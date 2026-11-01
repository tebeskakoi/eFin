import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(size / 6),
      decoration: BoxDecoration(
        color: context.colors.primary,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.person_rounded,
        size: size / 3 * 2,
        color: context.colors.textInverse,
      ),
    );
  }
}
