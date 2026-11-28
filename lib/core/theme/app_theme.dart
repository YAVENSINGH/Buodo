import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';
import 'app_theme_extension.dart';
import 'app_typography.dart';

/// AppTheme configuration for BUØDO.
abstract final class AppTheme {
  static ThemeData darkTheme({Color activeAccent = AppColors.accentEchoes}) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgPrimary,
      primaryColor: activeAccent,
      canvasColor: AppColors.bgPrimary,
      colorScheme: ColorScheme.dark(
        primary: activeAccent,
        surface: AppColors.surfaceCard,
        onSurface: AppColors.textPrimary,
        outline: AppColors.borderLine,
        secondary: AppColors.surfaceCardSecondary,
      ),
      fontFamily: 'Rubik',
      textTheme: const TextTheme(
        headlineLarge: AppTypography.screenTitle,
        headlineMedium: AppTypography.cardTitleBig,
        headlineSmall: AppTypography.sectionHeader,
        titleMedium: AppTypography.itemTitle,
        bodyLarge: AppTypography.body,
        bodyMedium: AppTypography.bodyMuted,
        labelMedium: AppTypography.label,
        labelSmall: AppTypography.caption,
      ),
      extensions: [
        BuodoThemeColors(
          accent: activeAccent,
          bgPrimary: AppColors.bgPrimary,
          surfaceCard: AppColors.surfaceCard,
          surfaceCardSecondary: AppColors.surfaceCardSecondary,
          borderLine: AppColors.borderLine,
          buttonDefault: AppColors.buttonDefault,
          textMuted: AppColors.textMuted,
          textSecondary: AppColors.textSecondary,
          textPrimary: AppColors.textPrimary,
        ),
      ],
    );
  }
}
