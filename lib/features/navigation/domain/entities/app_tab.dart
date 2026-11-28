import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';

enum AppTab {
  echoes,
  discover,
  journal,
  care,
  insights;

  String get label {
    switch (this) {
      case AppTab.echoes:
        return 'Echoes';
      case AppTab.discover:
        return 'Discover';
      case AppTab.journal:
        return 'Journal';
      case AppTab.care:
        return 'Care';
      case AppTab.insights:
        return 'Insights';
    }
  }

  Color get accentColor {
    switch (this) {
      case AppTab.echoes:
        return AppColors.accentEchoes;
      case AppTab.discover:
        return AppColors.accentDiscover;
      case AppTab.journal:
        return AppColors.accentJournal;
      case AppTab.care:
        return AppColors.accentCare;
      case AppTab.insights:
        return AppColors.accentInsights;
    }
  }

  IconData get icon {
    switch (this) {
      case AppTab.echoes:
        return Icons.graphic_eq_rounded;
      case AppTab.discover:
        return Icons.auto_awesome_rounded;
      case AppTab.journal:
        return Icons.menu_book_rounded;
      case AppTab.care:
        return Icons.favorite_border_rounded;
      case AppTab.insights:
        return Icons.show_chart_rounded;
    }
  }
}
