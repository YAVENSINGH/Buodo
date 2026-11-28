import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_modal_sheet.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../navigation/domain/entities/app_tab.dart';
import '../../../navigation/presentation/controllers/navigation_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../controllers/care_controller.dart';
import '../widgets/calm_sheet.dart';
import '../widgets/nurish_sheet.dart';

class CareScreen extends ConsumerWidget {
  const CareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.buodoColors;
    final appointments = ref.watch(careControllerProvider);
    final careController = ref.read(careControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Care', style: AppTypography.screenTitle),
              GestureDetector(
                onTap: () {
                  ref.read(profileControllerProvider.notifier).open();
                },
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.avatarBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3.0),
                  ),
                  alignment: Alignment.center,
                  child: const Text('Ø', style: AppTypography.avatarMonogram),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Consultations Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surfaceCard,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: colors.borderLine, width: 1.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Consultations', style: AppTypography.sectionHeader),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF241D36),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Professional',
                        style: AppTypography.tagText.copyWith(
                          color: AppColors.accentCare,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Talk to a qualified professional. Browse and save profiles in Discover.',
                  style: AppTypography.bodyMuted.copyWith(color: colors.textMuted),
                ),
                const SizedBox(height: 16),
                AppPillButton(
                  label: 'Find a professional',
                  isFullWidth: true,
                  onPressed: () {
                    ref
                        .read(navigationControllerProvider.notifier)
                        .setTab(AppTab.discover);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Side-by-side Quick Care: CALM & NURISH
          Row(
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      showAppModalSheet(
                        context: context,
                        child: const CalmSheet(),
                      );
                    },
                    borderRadius: BorderRadius.circular(28),
                    child: Ink(
                      height: 190,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: colors.surfaceCard,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: colors.borderLine, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('CALM', style: AppTypography.label),
                          const Center(
                            child: Icon(
                              Icons.air_rounded,
                              size: 64,
                              color: AppColors.autumn,
                            ),
                          ),
                          const Text('Breathe', style: AppTypography.bodySecondary),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      showAppModalSheet(
                        context: context,
                        child: const NurishSheet(),
                      );
                    },
                    borderRadius: BorderRadius.circular(28),
                    child: Ink(
                      height: 190,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: colors.surfaceCard,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: colors.borderLine, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('NURISH', style: AppTypography.label),
                          const Center(
                            child: Icon(
                              Icons.eco_rounded,
                              size: 64,
                              color: AppColors.green,
                            ),
                          ),
                          const Text('Nourish', style: AppTypography.bodySecondary),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Appointments Section
          const Text('Appointments', style: AppTypography.sectionHeader),
          const SizedBox(height: 12),

          if (appointments.isNotEmpty)
            ...appointments.asMap().entries.map((entry) {
              final index = entry.key;
              final appt = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: colors.surfaceCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colors.borderLine, width: 1.0),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(appt.professionalName,
                            style: AppTypography.itemTitleMedium),
                        const SizedBox(height: 2),
                        Text(
                          appt.timeSlot,
                          style: AppTypography.bodyMuted
                              .copyWith(color: colors.textMuted),
                        ),
                      ],
                    ),
                    AppPillButton(
                      label: 'Cancel',
                      isSmall: true,
                      variant: AppPillButtonVariant.ghost,
                      onPressed: () {
                        careController.cancelAppointment(index);
                      },
                    ),
                  ],
                ),
              );
            })
          else
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.surfaceCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colors.borderLine, width: 1.0),
              ),
              child: Text(
                'No appointments yet. Book one from Discover.',
                style: AppTypography.bodyMuted.copyWith(color: colors.textMuted),
              ),
            ),

          const SizedBox(height: 14),
          const Center(
            child: Text(
              'Booking is a prototype interaction. It must connect to a booking service before it is live.',
              textAlign: TextAlign.center,
              style: AppTypography.caption,
            ),
          ),
        ],
      ),
    );
  }
}
