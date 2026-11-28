import 'package:hive_ce/hive.dart';
import '../../../../core/services/hive_init.dart';
import '../../../echoes/domain/entities/mood.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/repositories/journal_repository.dart';

class JournalRepositoryImpl implements JournalRepository {
  JournalRepositoryImpl() {
    _box = Hive.box<JournalEntry>(HiveInitService.journalBoxName);
    _initSeedIfEmpty();
  }

  late final Box<JournalEntry> _box;

  void _initSeedIfEmpty() {
    // Agar box me pehle se data hai, toh demo data dubara inject mat karo
    if (_box.isNotEmpty) return;

    final seedEntries = [
      JournalEntry(
        id: 'j1',
        date: DateTime(2026, 10, 10, 21, 40),
        mood: Mood.calm,
        text:
            'What helped you feel better?\nWalked without my phone for twenty minutes. Noticed how loud the evening birds are.',
      ),
      JournalEntry(
        id: 'j2',
        date: DateTime(2026, 10, 8, 22, 5),
        mood: Mood.anxious,
        text:
            'What felt difficult?\nWaiting on a reply. I keep checking even though I know it won’t come faster.',
      ),
      JournalEntry(
        id: 'j3',
        date: DateTime(2026, 9, 29, 20, 15),
        mood: Mood.happy,
        text: 'One good moment: dinner with the family, nobody on screens.',
      ),
    ];

    for (final entry in seedEntries) {
      _box.put(entry.id, entry);
    }
  }

  @override
  List<JournalEntry> getEntries() {
    final entries = _box.values.toList();
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  @override
  void addEntry(JournalEntry entry) {
    _box.put(entry.id, entry);
  }

  @override
  void updateEntry(JournalEntry entry) {
    _box.put(entry.id, entry);
  }

  @override
  void deleteEntry(String id) {
    _box.delete(id);
  }
}
