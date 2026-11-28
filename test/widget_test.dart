import 'dart:io';

import 'package:buodo/core/services/hive_init.dart';
import 'package:buodo/features/care/domain/entities/appointment.dart';
import 'package:buodo/features/echoes/domain/entities/checkin.dart';
import 'package:buodo/features/echoes/domain/entities/echo.dart';
import 'package:buodo/features/echoes/domain/entities/mood.dart';
import 'package:buodo/features/journal/domain/entities/journal_entry.dart';
import 'package:buodo/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = Directory.systemTemp.createTempSync('buodo_widget_test_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(MoodAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(JournalEntryAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(EchoAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(CheckInAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(AppointmentAdapter());

    await Future.wait([
      Hive.openBox<JournalEntry>(HiveInitService.journalBoxName),
      Hive.openBox<Echo>(HiveInitService.echoesBoxName),
      Hive.openBox<CheckIn>(HiveInitService.checkInsBoxName),
      Hive.openBox<Appointment>(HiveInitService.appointmentsBoxName),
    ]);
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('App launches and displays Echoes main screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: BuodoApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Echoes'), findsOneWidget);
    expect(find.text('Create Echo'), findsOneWidget);
  });
}
