import 'package:hive_ce/hive.dart';

class PreferencesService {
  PreferencesService(this._box);
  final Box<dynamic> _box;

  static const String _accentKey = 'accent';
  static const String _streakKey = 'streak';

  Future<void> saveAccent(String accent) async {
    if (accent.trim().isEmpty) {
      throw ArgumentError.value(accent, 'accent');
    }

    await _box.put(_accentKey, accent.trim());
  }

  String getAccent() {
    final value = _box.get(_accentKey);

    return value is String && value.trim().isNotEmpty ? value.trim() : 'auto';
  }

  Future<void> saveStreak(int streak) async {
    if (streak < 0) {
      throw ArgumentError.value(streak, 'streak');
    }

    await _box.put(_streakKey, streak);
  }

  int getStreak() {
    final value = _box.get(_streakKey);

    return value is int && value >= 0 ? value : 0;
  }
}
