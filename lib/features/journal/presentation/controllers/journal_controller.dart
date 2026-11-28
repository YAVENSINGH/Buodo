import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../echoes/domain/entities/mood.dart';
import '../../data/repositories/journal_repository_impl.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/repositories/journal_repository.dart';

// keepAlive: true ensures repository is created ONCE and reused across rebuilds
final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  ref.keepAlive();
  return JournalRepositoryImpl();
});

class JournalState {
  const JournalState({
    required this.entries,
    this.searchQuery = '',
  });

  final List<JournalEntry> entries;
  final String searchQuery;

  JournalState copyWith({
    List<JournalEntry>? entries,
    String? searchQuery,
  }) {
    return JournalState(
      entries: entries ?? this.entries,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class JournalController extends Notifier<JournalState> {
  late final JournalRepository _repo;

  @override
  JournalState build() {
    _repo = ref.watch(journalRepositoryProvider);
    return JournalState(entries: _repo.getEntries());
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void saveEntry({String? id, Mood? mood, required String text}) {
    if (id != null) {
      final existing = _repo.getEntries().firstWhere((e) => e.id == id);
      _repo.updateEntry(existing.copyWith(mood: mood, text: text));
    } else {
      final newEntry = JournalEntry(
        id: 'j${DateTime.now().millisecondsSinceEpoch}',
        date: DateTime.now(),
        mood: mood,
        text: text,
      );
      _repo.addEntry(newEntry);
    }
    state = state.copyWith(entries: _repo.getEntries());
  }

  void deleteEntry(String id) {
    _repo.deleteEntry(id);
    state = state.copyWith(entries: _repo.getEntries());
  }
}

final journalControllerProvider =
    NotifierProvider<JournalController, JournalState>(JournalController.new);
