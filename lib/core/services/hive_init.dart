import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/care/domain/entities/appointment.dart';
import '../../features/echoes/domain/entities/checkin.dart';
import '../../features/echoes/domain/entities/echo.dart';
import '../../features/echoes/domain/entities/mood.dart';
import '../../features/journal/domain/entities/journal_entry.dart';

class HiveInitService {
  // Box names ko constants rakhte hain taaki typo na ho
  static const String journalBoxName = 'journal_entries';
  static const String echoesBoxName = 'user_echoes';
  static const String checkInsBoxName = 'daily_checkins';
  static const String appointmentsBoxName = 'user_appointments';
  static const String authBoxName = 'auth_session';
  static const String preferenceBoxName = 'user_preference';

  static Future<void> init() async {
    // 1. Phone ka storage folder get karo
    final dir = await getApplicationDocumentsDirectory();

    // 2. Hive ko initialize karo us folder path par
    Hive.init(dir.path);

    // 3. Generated TypeAdapters register karo (har model ke liye ek adapter)
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(MoodAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(JournalEntryAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(EchoAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(CheckInAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(AppointmentAdapter());

    // 4. Boxes open karo
    await Future.wait([
      Hive.openBox<JournalEntry>(journalBoxName),
      Hive.openBox<Echo>(echoesBoxName),
      Hive.openBox<CheckIn>(checkInsBoxName),
      Hive.openBox<Appointment>(appointmentsBoxName),
      Hive.openBox(authBoxName),
      Hive.openBox(preferenceBoxName),
    ]);
  }
}
