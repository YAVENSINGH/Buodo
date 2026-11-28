import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Centralized semantic typography system for BUØDO.
/// Strictly forbids hardcoded inline TextStyle declarations in presentation widgets.
abstract final class AppTypography {
  static const TextStyle splashBrand = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w300,
    letterSpacing: 3.0,
    color: AppColors.splashBrandText,
  );

  static const TextStyle screenTitle = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle metricCounter = TextStyle(
    fontSize: 56,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle cardTitleBig = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle sheetTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionHeader = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle cardHeading = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle itemTitle = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle itemTitleMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle pillText = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    color: AppColors.textDark,
  );

  static const TextStyle pillSmallText = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.textMuted,
  );

  static const TextStyle chipText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
    color: AppColors.textMuted,
  );

  static const TextStyle tagText = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textMuted,
  );

  static const TextStyle recordingTimer = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle avatarMonogram = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w500,
    color: AppColors.avatarText,
  );

  static const TextStyle profileAvatarMonogram = TextStyle(
    fontSize: 64,
    fontWeight: FontWeight.w300,
    color: AppColors.splashBrandText,
  );
}
