import '../entities/journal_entry.dart';

abstract class JournalRepository {
  List<JournalEntry> getEntries();
  void addEntry(JournalEntry entry);
  void updateEntry(JournalEntry entry);
  void deleteEntry(String id);
}
