import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Custom ThemeExtension providing semantic tokens and dynamic tab accenting.
@immutable
class BuodoThemeColors extends ThemeExtension<BuodoThemeColors> {
  const BuodoThemeColors({
    required this.accent,
    required this.bgPrimary,
    required this.surfaceCard,
    required this.surfaceCardSecondary,
    required this.borderLine,
    required this.buttonDefault,
    required this.textMuted,
    required this.textSecondary,
    required this.textPrimary,
  });

  final Color accent;
  final Color bgPrimary;
  final Color surfaceCard;
  final Color surfaceCardSecondary;
  final Color borderLine;
  final Color buttonDefault;
  final Color textMuted;
  final Color textSecondary;
  final Color textPrimary;

  factory BuodoThemeColors.fallback({Color accent = AppColors.accentEchoes}) {
    return BuodoThemeColors(
      accent: accent,
      bgPrimary: AppColors.bgPrimary,
      surfaceCard: AppColors.surfaceCard,
      surfaceCardSecondary: AppColors.surfaceCardSecondary,
      borderLine: AppColors.borderLine,
      buttonDefault: AppColors.buttonDefault,
      textMuted: AppColors.textMuted,
      textSecondary: AppColors.textSecondary,
      textPrimary: AppColors.textPrimary,
    );
  }

  @override
  BuodoThemeColors copyWith({
    Color? accent,
    Color? bgPrimary,
    Color? surfaceCard,
    Color? surfaceCardSecondary,
    Color? borderLine,
    Color? buttonDefault,
    Color? textMuted,
    Color? textSecondary,
    Color? textPrimary,
  }) {
    return BuodoThemeColors(
      accent: accent ?? this.accent,
      bgPrimary: bgPrimary ?? this.bgPrimary,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceCardSecondary: surfaceCardSecondary ?? this.surfaceCardSecondary,
      borderLine: borderLine ?? this.borderLine,
      buttonDefault: buttonDefault ?? this.buttonDefault,
      textMuted: textMuted ?? this.textMuted,
      textSecondary: textSecondary ?? this.textSecondary,
      textPrimary: textPrimary ?? this.textPrimary,
    );
  }

  @override
  BuodoThemeColors lerp(ThemeExtension<BuodoThemeColors>? other, double t) {
    if (other is! BuodoThemeColors) return this;
    return BuodoThemeColors(
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t) ?? bgPrimary,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t) ?? surfaceCard,
      surfaceCardSecondary:
          Color.lerp(surfaceCardSecondary, other.surfaceCardSecondary, t) ??
              surfaceCardSecondary,
      borderLine: Color.lerp(borderLine, other.borderLine, t) ?? borderLine,
      buttonDefault:
          Color.lerp(buttonDefault, other.buttonDefault, t) ?? buttonDefault,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
    );
  }
}

extension BuodoThemeContext on BuildContext {
  BuodoThemeColors get buodoColors =>
      Theme.of(this).extension<BuodoThemeColors>() ??
      BuodoThemeColors.fallback();
}
