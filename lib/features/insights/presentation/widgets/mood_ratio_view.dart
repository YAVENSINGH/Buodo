import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../echoes/domain/entities/checkin.dart';
import '../../../echoes/domain/entities/mood.dart';

class MoodRatioView extends StatelessWidget {
  const MoodRatioView({super.key, required this.monthCheckIns});

  final List<CheckIn> monthCheckIns;

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;
    final total = monthCheckIns.length;

    if (total == 0) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        alignment: Alignment.center,
        child: const Text('No check-ins this month.', style: AppTypography.bodyMuted),
      );
    }

    final ratios = Mood.values
        .map((m) {
          final count = monthCheckIns.where((c) => c.mood == m).length;
          return (mood: m, count: count);
        })
        .where((r) => r.count > 0)
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    return Column(
      children: ratios.map((item) {
        final percentage = ((item.count / total) * 100).round();

        return Padding(
          padding: const EdgeInsets.only(bottom: 22.0),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colors.surfaceCardSecondary,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.borderLine, width: 1.0),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: item.mood.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(item.mood.label,
                            style: AppTypography.cardHeading.copyWith(fontSize: 20)),
                        Text('${item.count}',
                            style: AppTypography.cardHeading.copyWith(fontSize: 19)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final maxBarWidth = constraints.maxWidth * 0.78;
                                final barWidth = max(
                                  maxBarWidth * (percentage / 100.0),
                                  8.0,
                                );
                                return Container(
                                  height: 10,
                                  width: barWidth,
                                  decoration: BoxDecoration(
                                    color: item.mood.color,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        Text('$percentage%', style: AppTypography.bodyMuted),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
