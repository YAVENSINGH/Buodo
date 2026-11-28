import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../echoes/domain/entities/mood.dart';
import '../../../journal/domain/entities/journal_entry.dart';

class JournalingView extends StatelessWidget {
  const JournalingView({super.key, required this.monthEntries});

  final List<JournalEntry> monthEntries;

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;
    final entriesCount = monthEntries.length;
    final distinctDays = monthEntries.map((e) => e.date.day).toSet().length;

    final moodLabels = Mood.values
        .map((m) {
          final count = monthEntries.where((e) => e.mood == m).length;
          return (mood: m, count: count);
        })
        .where((r) => r.count > 0)
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surfaceCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colors.borderLine, width: 1.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Entries', style: AppTypography.label),
                    const SizedBox(height: 4),
                    Text('$entriesCount', style: AppTypography.cardTitleBig),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surfaceCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colors.borderLine, width: 1.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Days written', style: AppTypography.label),
                    const SizedBox(height: 4),
                    Text('$distinctDays', style: AppTypography.cardTitleBig),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        if (moodLabels.isNotEmpty)
          ...moodLabels.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: item.mood.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(item.mood.label,
                          style:
                              AppTypography.itemTitleMedium.copyWith(fontSize: 18)),
                    ],
                  ),
                  Text(
                    '${item.count} ${item.count > 1 ? 'entries' : 'entry'}',
                    style: AppTypography.bodyMuted,
                  ),
                ],
              ),
            );
          })
        else
          Container(
            padding: const EdgeInsets.symmetric(vertical: 30),
            alignment: Alignment.center,
            child: const Text(
              'No labelled entries this month.',
              style: AppTypography.bodyMuted,
            ),
          ),
      ],
    );
  }
}
