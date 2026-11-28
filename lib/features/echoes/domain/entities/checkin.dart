import 'package:hive_ce/hive.dart';
import 'mood.dart';

part 'checkin.g.dart';

@HiveType(typeId: 3)
class CheckIn {
  const CheckIn({
    required this.date,
    required this.mood,
    this.note = '',
  });

  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final Mood mood;

  @HiveField(2)
  final String note;

  CheckIn copyWith({
    DateTime? date,
    Mood? mood,
    String? note,
  }) {
    return CheckIn(
      date: date ?? this.date,
      mood: mood ?? this.mood,
      note: note ?? this.note,
    );
  }
}
