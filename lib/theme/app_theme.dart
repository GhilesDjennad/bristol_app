import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.backgroundLight,
    colorScheme: ColorScheme.light(
      primary: AppColors.accentLight,
      surface: AppColors.surfaceLight,
      onSurface: AppColors.textPrimaryLight,
    ),
    textTheme: TextTheme(
      headlineSmall: AppTextStyles.screenTitle(AppColors.textPrimaryLight),
      titleMedium: AppTextStyles.sectionTitle(AppColors.textPrimaryLight),
      bodyMedium: AppTextStyles.body(AppColors.textPrimaryLight),
      bodySmall: AppTextStyles.caption(AppColors.textSecondaryLight),
      labelLarge: AppTextStyles.buttonLabel(AppColors.textPrimaryLight),
    ),
  );

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    colorScheme: ColorScheme.dark(
      primary: AppColors.accentDark,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textPrimaryDark,
    ),
    textTheme: TextTheme(
      headlineSmall: AppTextStyles.screenTitle(AppColors.textPrimaryDark),
      titleMedium: AppTextStyles.sectionTitle(AppColors.textPrimaryDark),
      bodyMedium: AppTextStyles.body(AppColors.textPrimaryDark),
      bodySmall: AppTextStyles.caption(AppColors.textSecondaryDark),
      labelLarge: AppTextStyles.buttonLabel(AppColors.textPrimaryDark),
    ),
  );
}
