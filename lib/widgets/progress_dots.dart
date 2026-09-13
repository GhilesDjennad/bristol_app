import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ProgressDots extends StatelessWidget {
  final int total;
  final int current; // 0-indexed

  const ProgressDots({super.key, required this.total, required this.current});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filled = isDark ? AppColors.accentDark : AppColors.accentLight;
    final empty = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index <= current ? filled : empty,
          ),
        );
      }),
    );
  }
}
