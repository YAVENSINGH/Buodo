import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';

part 'mood.g.dart';

@HiveType(typeId: 0)
enum Mood {
  @HiveField(0)
  happy('Happy', AppColors.moodHappy),

  @HiveField(1)
  calm('Calm', AppColors.moodCalm),

  @HiveField(2)
  okay('Okay', AppColors.moodOkay),

  @HiveField(3)
  anxious('Anxious', AppColors.moodAnxious),

  @HiveField(4)
  sad('Sad', AppColors.moodSad),

  @HiveField(5)
  overwhelmed('Overwhelmed', AppColors.moodOverwhelmed);

  const Mood(this.label, this.color);

  final String label;
  final Color color;

  static Mood? fromLabel(String? label) {
    if (label == null) return null;
    for (final mood in Mood.values) {
      if (mood.label.toLowerCase() == label.toLowerCase()) return mood;
    }
    return null;
  }
}
