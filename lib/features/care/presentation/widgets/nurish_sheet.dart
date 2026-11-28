import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_pill_button.dart';

class NurishSheet extends StatelessWidget {
  const NurishSheet({super.key});

  static const List<String> _tips = [
    'Drink a glass of water',
    'Have something with protein and colour',
    'Eat slowly, away from screens for one meal',
    'Keep a snack nearby on busy days',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'NURISH',
          style: AppTypography.sheetTitle.copyWith(color: AppColors.green),
        ),
        const SizedBox(height: 4),
        const Text(
          'General ideas, not medical or dietary advice.',
          style: AppTypography.bodyMuted,
        ),
        const SizedBox(height: 18),
        ..._tips.map((tip) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.borderLine, width: 1.0),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.eco_rounded,
                  color: AppColors.green,
                  size: 22,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(tip, style: AppTypography.bodySecondary),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 14),
        AppPillButton(
          label: 'Done',
          isFullWidth: true,
          customBackgroundColor: AppColors.green,
          customTextColor: AppColors.textDark,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
