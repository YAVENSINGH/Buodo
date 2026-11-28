import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../../core/widgets/app_toast_overlay.dart';
import '../../../care/domain/entities/appointment.dart';
import '../../../care/presentation/controllers/care_controller.dart';
import '../../../navigation/domain/entities/app_tab.dart';
import '../../../navigation/presentation/controllers/navigation_controller.dart';
import '../../domain/entities/professional.dart';
import '../controllers/discover_controller.dart';

class BookingConsultationSheet extends ConsumerStatefulWidget {
  const BookingConsultationSheet({
    super.key,
    required this.professional,
    this.initialSlot,
  });

  final Professional professional;
  final String? initialSlot;

  @override
  ConsumerState<BookingConsultationSheet> createState() =>
      _BookingConsultationSheetState();
}

class _BookingConsultationSheetState
    extends ConsumerState<BookingConsultationSheet> {
  String? _selectedSlot;

  @override
  void initState() {
    super.initState();
    _selectedSlot = widget.initialSlot;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;
    final discoverState = ref.watch(discoverControllerProvider);
    final appointments = ref.watch(careControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.professional.name, style: AppTypography.sheetTitle),
        const SizedBox(height: 4),
        Text(
          '${widget.professional.role} · Pick a time',
          style: AppTypography.bodyMuted.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: discoverState.slots.map((slot) {
            final isBooked = appointments.any(
              (a) =>
                  a.professionalName == widget.professional.name &&
                  a.timeSlot == slot,
            );
            final isSelected = !isBooked && _selectedSlot == slot;

            return Opacity(
              opacity: isBooked ? 0.45 : 1.0,
              child: AppChip(
                label: isBooked ? '$slot · Booked' : slot,
                isSelected: isSelected,
                onTap: () {
                  if (isBooked) {
                    ref
                        .read(toastProvider.notifier)
                        .show('This slot is already booked');
                    return;
                  }
                  setState(() => _selectedSlot = slot);
                },
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 26),
        AppPillButton(
          label: 'Confirm booking',
          isFullWidth: true,
          onPressed: () {
            if (_selectedSlot == null) {
              ref.read(toastProvider.notifier).show('Pick a time');
              return;
            }

            final added = ref
                .read(careControllerProvider.notifier)
                .addAppointment(
                  Appointment(
                    professionalName: widget.professional.name,
                    timeSlot: _selectedSlot!,
                  ),
                );

            if (!added) {
              ref
                  .read(toastProvider.notifier)
                  .show('This slot is already booked');
              return;
            }

            Navigator.pop(context);
            ref
                .read(navigationControllerProvider.notifier)
                .setTab(AppTab.care);
            ref.read(toastProvider.notifier).show('Consultation booked');
          },
        ),
        const SizedBox(height: 14),
        const Text(
          'Prototype only. Real bookings need a connected scheduling service.',
          textAlign: TextAlign.center,
          style: AppTypography.caption,
        ),
      ],
    );
  }
}
