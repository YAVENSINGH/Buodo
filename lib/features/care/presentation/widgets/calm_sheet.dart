import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/animated_breathing.dart';
import '../../../../core/widgets/app_pill_button.dart';

class CalmSheet extends StatelessWidget {
  const CalmSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'CALM',
          style: AppTypography.sheetTitle.copyWith(color: AppColors.autumn),
        ),
        const SizedBox(height: 4),
        const Text(
          'Breathe in as the circle grows, out as it shrinks.',
          style: AppTypography.bodyMuted,
        ),
        const SizedBox(height: 20),
        const Center(
          child: AnimatedBreathingCircle(),
        ),
        const SizedBox(height: 20),
        AppPillButton(
          label: 'Done',
          isFullWidth: true,
          customBackgroundColor: AppColors.autumn,
          customTextColor: AppColors.textDark,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
