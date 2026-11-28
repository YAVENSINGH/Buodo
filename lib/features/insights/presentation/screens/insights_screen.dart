import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/custom_trend_chart.dart';
import '../../../echoes/presentation/controllers/echoes_controller.dart';
import '../../../journal/presentation/controllers/journal_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../controllers/insights_controller.dart';
import '../widgets/journaling_view.dart';
import '../widgets/mood_ratio_view.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.buodoColors;
    final insightsState = ref.watch(insightsControllerProvider);
    final insightsController = ref.read(insightsControllerProvider.notifier);

    final echoesRepo = ref.watch(echoesRepositoryProvider);
    final journalState = ref.watch(journalControllerProvider);

    final allCheckIns = echoesRepo.getCheckIns();
    final allJournal = journalState.entries;

    // Filter by mood if cycle filter is not 'All'
    final filteredCheckIns = allCheckIns.where((c) {
      if (insightsState.filter == 'All') return true;
      return c.mood.label == insightsState.filter;
    }).toList();

    // 6 months counts (July [6] to December [11])
    final months = InsightsController.availableMonths;
    final counts = months.map((m) {
      if (insightsState.activeTab == 'ratio') {
        return filteredCheckIns.where((c) => c.date.month == m + 1).length;
      } else {
        return allJournal.where((j) => j.date.month == m + 1).length;
      }
    }).toList();

    final selectedMonthIdx = months.indexOf(insightsState.selectedMonth);

    // Month specific data
    final monthCheckIns = filteredCheckIns
        .where((c) => c.date.month == insightsState.selectedMonth + 1)
        .toList();
    final monthJournalEntries = allJournal
        .where((j) => j.date.month == insightsState.selectedMonth + 1)
        .toList();

    final metricCount = insightsState.activeTab == 'ratio'
        ? monthCheckIns.length
        : monthJournalEntries.length;

    final monthName = DateFormatter.monthFull[insightsState.selectedMonth];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Insights', style: AppTypography.screenTitle),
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

          // Cycle Filter Button
          Center(
            child: InkWell(
              onTap: () => insightsController.cycleFilter(),
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      insightsState.filter == 'All'
                          ? 'All moods'
                          : insightsState.filter,
                      style: AppTypography.cardHeading.copyWith(
                        fontSize: 18,
                        color: const Color(0xFFC9CAD0),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: Color(0xFFC9CAD0),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),

          // Big Metric Counter
          Center(
            child: Text('$metricCount', style: AppTypography.metricCounter),
          ),
          Center(
            child: Text(
              '${insightsState.activeTab == 'ratio' ? 'check-ins' : 'journal entries'} in $monthName',
              style: AppTypography.bodyMuted,
            ),
          ),
          const SizedBox(height: 12),

          // Interactive Trend Chart
          CustomTrendChart(
            counts: counts,
            selectedMonthIndex: selectedMonthIdx,
            lineColor: AppColors.accentInsights,
          ),
          const SizedBox(height: 10),

          // Months selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: months.map((m) {
              final isSelected = insightsState.selectedMonth == m;
              return GestureDetector(
                onTap: () => insightsController.selectMonth(m),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? colors.surfaceCardSecondary : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    border: isSelected
                        ? Border.all(color: colors.borderLine, width: 1.0)
                        : null,
                  ),
                  child: Text(
                    DateFormatter.monthAbbr[m],
                    style: AppTypography.chipText.copyWith(
                      color: isSelected ? colors.textPrimary : colors.textMuted,
                      fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          // Segmented tab switcher
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.surfaceCard,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.borderLine, width: 1.0),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => insightsController.setTab('ratio'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: insightsState.activeTab == 'ratio'
                            ? colors.surfaceCardSecondary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Mood ratio',
                        style: AppTypography.chipText.copyWith(
                          color: insightsState.activeTab == 'ratio'
                              ? colors.textPrimary
                              : colors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => insightsController.setTab('journal'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: insightsState.activeTab == 'journal'
                            ? colors.surfaceCardSecondary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Journaling',
                        style: AppTypography.chipText.copyWith(
                          color: insightsState.activeTab == 'journal'
                              ? colors.textPrimary
                              : colors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Body View
          if (insightsState.activeTab == 'ratio')
            MoodRatioView(monthCheckIns: monthCheckIns)
          else
            JournalingView(monthEntries: monthJournalEntries),

          const SizedBox(height: 16),
          const Center(
            child: Text(
              'A descriptive summary of what you chose to log. It is not a diagnosis, score or ranking.',
              textAlign: TextAlign.center,
              style: AppTypography.caption,
            ),
          ),
        ],
      ),
    );
  }
}
