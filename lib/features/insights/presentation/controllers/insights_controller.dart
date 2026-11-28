import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../echoes/domain/entities/mood.dart';

class InsightsState {
  const InsightsState({
    this.selectedMonth = 9, // October (0-indexed: 9)
    this.filter = 'All',
    this.activeTab = 'ratio', // 'ratio' or 'journal'
  });

  final int selectedMonth; // 6 (Jul) to 11 (Dec)
  final String filter;
  final String activeTab;

  InsightsState copyWith({
    int? selectedMonth,
    String? filter,
    String? activeTab,
  }) {
    return InsightsState(
      selectedMonth: selectedMonth ?? this.selectedMonth,
      filter: filter ?? this.filter,
      activeTab: activeTab ?? this.activeTab,
    );
  }
}

class InsightsController extends Notifier<InsightsState> {
  static const List<int> availableMonths = [6, 7, 8, 9, 10, 11]; // Jul - Dec

  @override
  InsightsState build() {
    return const InsightsState();
  }

  void selectMonth(int month) {
    state = state.copyWith(selectedMonth: month);
  }

  void setTab(String tab) {
    state = state.copyWith(activeTab: tab);
  }

  void cycleFilter() {
    final options = ['All', ...Mood.values.map((m) => m.label)];
    final currentIndex = options.indexOf(state.filter);
    final nextIndex = (currentIndex + 1) % options.length;
    state = state.copyWith(filter: options[nextIndex]);
  }
}

final insightsControllerProvider =
    NotifierProvider<InsightsController, InsightsState>(
        InsightsController.new);
