import 'package:hive_ce/hive.dart';
import '../../../echoes/domain/entities/mood.dart';

part 'journal_entry.g.dart';

@HiveType(typeId: 1)
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.date,
    this.mood,
    required this.text,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final Mood? mood;

  @HiveField(3)
  final String text;

  JournalEntry copyWith({
    String? id,
    DateTime? date,
    Mood? mood,
    String? text,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      text: text ?? this.text,
    );
  }
}
