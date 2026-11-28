import 'package:hive_ce/hive.dart';
import 'mood.dart';

part 'echo.g.dart';

@HiveType(typeId: 2)
class Echo {
  const Echo({
    required this.id,
    required this.name,
    required this.isAnon,
    required this.title,
    required this.mood,
    required this.durationSeconds,
    required this.timeAgo,
    this.relatableCount = 0,
    this.audioPath,
    this.waveformBars,
    this.isMine = false,
    this.isReacted = false,
    this.isSaved = false,
    this.isBlocked = false,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final bool isAnon;

  @HiveField(3)
  final String title;

  @HiveField(4)
  final Mood mood;

  @HiveField(5)
  final int durationSeconds;

  @HiveField(6)
  final String? audioPath;

  @HiveField(7)
  final List<double>? waveformBars;

  @HiveField(8)
  final String timeAgo;

  @HiveField(9)
  final int relatableCount;

  @HiveField(10)
  final bool isMine;

  @HiveField(11)
  final bool isReacted;

  @HiveField(12)
  final bool isSaved;

  @HiveField(13)
  final bool isBlocked;

  Echo copyWith({
    String? id,
    String? name,
    bool? isAnon,
    String? title,
    Mood? mood,
    int? durationSeconds,
    String? timeAgo,
    String? audioPath,
    List<double>? waveformBars,
    int? relatableCount,
    bool? isMine,
    bool? isReacted,
    bool? isSaved,
    bool? isBlocked,
  }) {
    return Echo(
      id: id ?? this.id,
      name: name ?? this.name,
      isAnon: isAnon ?? this.isAnon,
      title: title ?? this.title,
      mood: mood ?? this.mood,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      timeAgo: timeAgo ?? this.timeAgo,
      audioPath: audioPath ?? this.audioPath,
      waveformBars: waveformBars ?? this.waveformBars,
      relatableCount: relatableCount ?? this.relatableCount,
      isMine: isMine ?? this.isMine,
      isReacted: isReacted ?? this.isReacted,
      isSaved: isSaved ?? this.isSaved,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}
