import 'package:material_ui/material_ui.dart';

/// Centralized semantic color tokens for the BUØDO application.
/// Strictly forbids hardcoded colors in presentation widgets.
abstract final class AppColors {
  // --- Backgrounds & Surfaces ---
  static const Color bgPrimary = Color(0xFF0A0B0D);
  static const Color surfaceCard = Color(0xFF141518);
  static const Color surfaceCardSecondary = Color(0xFF1C1D21);
  static const Color borderLine = Color(0xFF25272C);
  static const Color buttonDefault = Color(0xFF2A2B30);
  static const Color activeNavBackground = Color(0xFF2C2D33);
  static const Color overlayDim = Color(0x99000000);

  // --- Typography Colors ---
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFDCDDE1);
  static const Color textMuted = Color(0xFF8B8E96);
  static const Color textDark = Color(0xFF14080C);
  static const Color textOnAccentDark = Color(0xFF08121F);
  static const Color textJournalDark = Color(0xFF2B1B10);

  // --- Dynamic Tab Accents ---
  static const Color accentEchoes = Color(0xFFFFB2C5); // Pink
  static const Color accentDiscover = Color(0xFFBDE0FE); // Blue
  static const Color accentJournal = Color(0xFFE2CDF4); // Sand / Neutral
  static const Color accentCare = Color(0xFFE2CDF4); // Purple
  static const Color accentInsights = Color(0xFFFFF6C1); // Yellow

  // --- Mood Colors ---
  static const Color moodHappy = Color(0xFFFFD84D);
  static const Color moodCalm = Color(0xFF7BD88F);
  static const Color moodOkay = Color(0xFF6FB1FF);
  static const Color moodAnxious = Color(0xFFFF9A4D);
  static const Color moodSad = Color(0xFFB28DFF);
  static const Color moodOverwhelmed = Color(0xFFFF7DA8);

  // --- Functional & Brand Accents ---
  static const Color terra = Color(0xFF0000FF);
  static const Color autumn = Color(0xFF8850E5);
  static const Color green = Color(0xFF7BD88F);
  static const Color destructive = Color(0xFFFF8A8A);
  static const Color waveformInactive = Color(0xFF3A3C43);
  static const Color splashBg = Color(0xFFFBEF9F);
  static const Color splashBrandText = Color(0xFFD08A45);
  static const Color avatarBg = Color(0xFFFFEDA8);
  static const Color avatarText = Color(0xFF7A4A1C);
}
