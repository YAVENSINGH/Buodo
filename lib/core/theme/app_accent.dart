import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

enum AppAccent {
  auto,
  blue,
  purple,
  green,
  orange;

  Color? get color {
    return switch (this) {
      AppAccent.auto => null,
      AppAccent.blue => AppColors.accentDiscover,
      AppAccent.purple => AppColors.accentCare,
      AppAccent.green => AppColors.green,
      AppAccent.orange => AppColors.moodAnxious,
    };
  }
}