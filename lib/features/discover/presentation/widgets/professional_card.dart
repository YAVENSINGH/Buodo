import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_modal_sheet.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../domain/entities/professional.dart';
import '../controllers/discover_controller.dart';
import 'booking_consultation_sheet.dart';

class ProfessionalCard extends ConsumerWidget {
  const ProfessionalCard({
    super.key,
    required this.professional,
  });

  final Professional professional;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.buodoColors;
    final initial = professional.name.replaceFirst('Dr. ', '').substring(0, 1);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  color: Color(0xFF17283D),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: AppTypography.itemTitle.copyWith(
                    color: AppColors.accentDiscover,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(professional.name, style: AppTypography.itemTitleMedium),
                    const SizedBox(height: 2),
                    Text(
                      professional.role,
                      style: AppTypography.bodyMuted.copyWith(color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  professional.isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: professional.isSaved
                      ? AppColors.accentDiscover
                      : colors.textMuted,
                ),
                onPressed: () {
                  ref
                      .read(discoverControllerProvider.notifier)
                      .toggleSave(professional.id);
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: professional.specializations.map((spec) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.surfaceCardSecondary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(spec, style: AppTypography.tagText),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          AppPillButton(
            label: 'Book consultation',
            isSmall: true,
            isFullWidth: true,
            onPressed: () {
              showAppModalSheet(
                context: context,
                child: BookingConsultationSheet(professional: professional),
              );
            },
          ),
        ],
      ),
    );
  }
}
