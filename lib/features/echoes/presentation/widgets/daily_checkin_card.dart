import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast_overlay.dart';
import '../../domain/entities/mood.dart';
import '../controllers/echoes_controller.dart';

class DailyCheckInCard extends ConsumerStatefulWidget {
  const DailyCheckInCard({super.key});

  @override
  ConsumerState<DailyCheckInCard> createState() => _DailyCheckInCardState();
}

class _DailyCheckInCardState extends ConsumerState<DailyCheckInCard> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;
    final state = ref.watch(echoesControllerProvider);
    final controller = ref.read(echoesControllerProvider.notifier);

    final bool isCompleted =
        (state.todayCheckIn != null || state.isCheckInSkipped) &&
            !state.isCheckingIn;

    if (isCompleted) {
      return Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surfaceCard,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: colors.borderLine, width: 1.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Today you feel', style: AppTypography.label),
                const SizedBox(height: 4),
                if (state.todayCheckIn != null)
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: state.todayCheckIn!.mood.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        state.todayCheckIn!.mood.label,
                        style: AppTypography.cardTitleBig,
                      ),
                    ],
                  )
                else
                  const Text('Check-in skipped', style: AppTypography.cardTitleBig),
              ],
            ),
            AppPillButton(
              label: state.todayCheckIn != null ? 'Change' : 'Check in',
              isSmall: true,
              variant: AppPillButtonVariant.ghost,
              onPressed: () {
                _noteController.text = state.todayCheckIn?.note ?? '';
                controller.reopenCheckIn();
              },
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1C1A12), Color(0xFF141518)],
          stops: [0.0, 0.7],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.borderLine, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('How do you feel?', style: AppTypography.cardTitleBig),
              TextButton(
                onPressed: () {
                  controller.skipCheckIn();
                },
                child: Text(
                  'Skip',
                  style: AppTypography.bodyMuted.copyWith(color: colors.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Mood.values.map((mood) {
              final isSelected = state.selectedDraftMood == mood;
              return AppChip(
                label: mood.label,
                isSelected: isSelected,
                dotColor: mood.color,
                customActiveColor: mood.color,
                onTap: () {
                  controller.selectDraftMood(mood);
                },
              );
            }).toList(),
          ),
          if (state.selectedDraftMood != null) ...[
            const SizedBox(height: 14),
            AppTextField(
              controller: _noteController,
              hintText: 'Add a short note (optional)',
              maxLines: 2,
              onChanged: (val) => controller.setDraftNote(val),
            ),
            const SizedBox(height: 12),
            AppPillButton(
              label: 'Save check-in',
              isFullWidth: true,
              customBackgroundColor: AppColors.moodHappy,
              customTextColor: AppColors.textDark,
              onPressed: () {
                controller.saveCheckIn();
                ref.read(toastProvider.notifier).show('Check-in saved');
              },
            ),
          ] else ...[
            const SizedBox(height: 12),
            const Text(
              'Optional. Pick one if you’d like to.',
              style: AppTypography.bodyMuted,
            ),
          ],
        ],
      ),
    );
  }
}
