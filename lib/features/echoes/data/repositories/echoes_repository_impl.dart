import 'package:hive_ce/hive.dart';
import '../../../../core/services/hive_init.dart';
import '../../domain/entities/checkin.dart';
import '../../domain/entities/echo.dart';
import '../../domain/entities/mood.dart';
import '../../domain/repositories/echoes_repository.dart';

class EchoesRepositoryImpl implements EchoesRepository {
  EchoesRepositoryImpl() {
    _echoesBox = Hive.box<Echo>(HiveInitService.echoesBoxName);
    _checkInsBox = Hive.box<CheckIn>(HiveInitService.checkInsBoxName);
    _initSeedIfEmpty();
  }

  late final Box<Echo> _echoesBox;
  late final Box<CheckIn> _checkInsBox;
  bool _isSkipped = false;

  void _initSeedIfEmpty() {
    if (_echoesBox.isEmpty) {
      final seedEchoes = [
        const Echo(
          id: 'e1',
          name: 'Meera',
          isAnon: false,
          title: 'Sunday evenings feel heavy',
          mood: Mood.anxious,
          durationSeconds: 42,
          timeAgo: '2h',
          relatableCount: 128,
        ),
        const Echo(
          id: 'e2',
          name: 'Anonymous',
          isAnon: true,
          title: 'A small win I almost missed today',
          mood: Mood.happy,
          durationSeconds: 65,
          timeAgo: '4h',
          relatableCount: 94,
        ),
        const Echo(
          id: 'e3',
          name: 'Anonymous',
          isAnon: true,
          title: 'Rain, chai and finally slowing down',
          mood: Mood.calm,
          durationSeconds: 28,
          timeAgo: '6h',
          relatableCount: 211,
        ),
        const Echo(
          id: 'e4',
          name: 'Imran',
          isAnon: false,
          title: 'Missing home more than I expected',
          mood: Mood.sad,
          durationSeconds: 51,
          timeAgo: '1d',
          relatableCount: 76,
        ),
        const Echo(
          id: 'e5',
          name: 'Anonymous',
          isAnon: true,
          title: 'Too many things at once',
          mood: Mood.overwhelmed,
          durationSeconds: 38,
          timeAgo: '1d',
          relatableCount: 143,
        ),
      ];

      for (final echo in seedEchoes) {
        _echoesBox.put(echo.id, echo);
      }
    }

    if (_checkInsBox.isEmpty) {
      // Seed historical check-ins across July - October 2026
      final seed = <int, List<int>>{
        6: [4, 6, 5, 4, 2, 1], // Jul
        7: [5, 5, 6, 3, 3, 2], // Aug
        8: [3, 7, 6, 5, 2, 3], // Sep
        9: [6, 7, 3, 4, 2, 1], // Oct
      };

      seed.forEach((month, counts) {
        for (int i = 0; i < counts.length; i++) {
          final count = counts[i];
          final mood = Mood.values[i];
          for (int k = 0; k < count; k++) {
            final day = 1 + ((k * 5 + i * 3) % 27);
            final checkIn = CheckIn(
              date: DateTime(2026, month + 1, day, 9 + i),
              mood: mood,
              note: '',
            );
            _checkInsBox.add(checkIn);
          }
        }
      });
    }
  }

  @override
  List<Echo> getEchoes() {
    // Reverse order taaki newly added echoes sabse upar dikhein
    return _echoesBox.values.toList().reversed.toList();
  }

  @override
  void addEcho(Echo echo) {
    _echoesBox.put(echo.id, echo);
  }

  @override
  void toggleReaction(String echoId) {
    final echo = _echoesBox.get(echoId);
    if (echo != null) {
      final newReacted = !echo.isReacted;
      final updated = echo.copyWith(
        isReacted: newReacted,
        relatableCount: echo.relatableCount + (newReacted ? 1 : -1),
      );
      _echoesBox.put(echoId, updated);
    }
  }

  @override
  void toggleSave(String echoId) {
    final echo = _echoesBox.get(echoId);
    if (echo != null) {
      final updated = echo.copyWith(isSaved: !echo.isSaved);
      _echoesBox.put(echoId, updated);
    }
  }

  @override
  void blockEcho(String echoId) {
    final echo = _echoesBox.get(echoId);
    if (echo != null) {
      final updated = echo.copyWith(isBlocked: true);
      _echoesBox.put(echoId, updated);
    }
  }

  @override
  List<CheckIn> getCheckIns() => _checkInsBox.values.toList();

  @override
  void saveCheckIn(CheckIn checkIn) {
    _isSkipped = false;
    _checkInsBox.add(checkIn);
  }

  @override
  CheckIn? getTodayCheckIn() {
    final now = DateTime.now();
    for (final checkIn in _checkInsBox.values.toList().reversed) {
      if (checkIn.date.year == now.year &&
          checkIn.date.month == now.month &&
          checkIn.date.day == now.day) {
        return checkIn;
      }
    }
    return null;
  }

  @override
  bool isCheckInSkipped() => _isSkipped;

  @override
  void setCheckInSkipped(bool skipped) {
    _isSkipped = skipped;
  }
}
