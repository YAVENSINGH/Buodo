import 'dart:io';

import 'package:buodo/core/services/hive_init.dart';
import 'package:buodo/core/utils/waveform_generator.dart';
import 'package:buodo/features/care/domain/entities/appointment.dart';
import 'package:buodo/features/care/presentation/controllers/care_controller.dart';
import 'package:buodo/features/discover/data/services/gemini_assistant_service.dart';
import 'package:buodo/features/discover/presentation/controllers/discover_controller.dart';
import 'package:buodo/features/echoes/domain/entities/checkin.dart';
import 'package:buodo/features/echoes/domain/entities/echo.dart';
import 'package:buodo/features/echoes/domain/entities/mood.dart';
import 'package:buodo/features/echoes/presentation/controllers/echoes_controller.dart';
import 'package:buodo/features/insights/presentation/controllers/insights_controller.dart';
import 'package:buodo/features/journal/domain/entities/journal_entry.dart';
import 'package:buodo/features/journal/presentation/controllers/journal_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = Directory.systemTemp.createTempSync('buodo_riverpod_test_');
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

  group('WaveformGenerator Tests', () {
    test('Generates deterministic 38 bar heights between 0.18 and 0.98', () {
      final bars1 = WaveformGenerator.generateBars('e1');
      final bars2 = WaveformGenerator.generateBars('e1');

      expect(bars1.length, 38);
      expect(bars1, equals(bars2));
      for (final bar in bars1) {
        expect(bar, greaterThanOrEqualTo(0.18));
        expect(bar, lessThanOrEqualTo(0.98));
      }
    });
  });

  group('Echoes Feature Tests', () {
    test('Daily check-in save, skip, and draft note', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(echoesControllerProvider.notifier);

      // Select mood
      controller.selectDraftMood(Mood.happy);
      expect(container.read(echoesControllerProvider).selectedDraftMood, Mood.happy);

      // Add note and save
      controller.setDraftNote('Had a great morning');
      controller.saveCheckIn();

      final state = container.read(echoesControllerProvider);
      expect(state.todayCheckIn, isNotNull);
      expect(state.todayCheckIn!.mood, Mood.happy);
      expect(state.todayCheckIn!.note, 'Had a great morning');
      expect(state.isCheckInSkipped, isFalse);

      // Skip check-in
      controller.skipCheckIn();
      expect(container.read(echoesControllerProvider).isCheckInSkipped, isTrue);
    });

    test('Echoes reactions, saves, and publishing', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(echoesControllerProvider.notifier);
      final initialCount = container.read(echoesControllerProvider).echoes.length;

      // Publish new echo
      controller.publishEcho(
        title: 'Morning reflection',
        mood: Mood.calm,
        durationSeconds: 30,
        isAnon: false,
      );

      final afterPublish = container.read(echoesControllerProvider);
      expect(afterPublish.echoes.length, initialCount + 1);
      final firstEcho = afterPublish.echoes.first;
      expect(firstEcho.title, 'Morning reflection');
      expect(firstEcho.name, 'Krishna');
      expect(firstEcho.isMine, isTrue);

      // Toggle relatable reaction
      final initialRel = firstEcho.relatableCount;
      controller.toggleReaction(firstEcho.id);
      expect(
        container.read(echoesControllerProvider).echoes.first.relatableCount,
        initialRel + 1,
      );

      // Toggle bookmark save
      controller.toggleSave(firstEcho.id);
      expect(
        container.read(echoesControllerProvider).echoes.first.isSaved,
        isTrue,
      );
    });
  });

  group('Discover & Assistant Tests', () {
    test('Filter professionals by specialization', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(discoverControllerProvider.notifier);
      controller.setFilter('Sleep');

      final state = container.read(discoverControllerProvider);
      expect(state.filter, 'Sleep');
    });

    test('Assistant query classification, booking, and reset', () async {
      final container = ProviderContainer(
        overrides: [
          geminiAssistantServiceProvider.overrideWithValue(
            GeminiAssistantService(apiKeyOverride: ''),
          ),
        ],
      );
      addTearDown(container.dispose);

      final assistant = container.read(assistantControllerProvider.notifier);

      // Test therapist query
      await assistant.sendMessage('Find a therapist');
      final msgs = container.read(assistantControllerProvider);
      expect(msgs.last.actionTarget, 'pros');

      // Test journal query
      await assistant.sendMessage('Open my journal');
      expect(container.read(assistantControllerProvider).last.actionTarget, 'journal');

      // Test breathing query
      await assistant.sendMessage('Help me calm and breathe');
      expect(container.read(assistantControllerProvider).last.actionTarget, 'calm');

      // Test direct booking and duplicate prevention
      final result1 = assistant.bookFromAssistant(
        professionalId: 1,
        timeSlot: 'Tue 16:30',
      );
      expect(result1, BookingResult.booked);
      expect(
        container.read(careControllerProvider).any(
              (a) =>
                  a.professionalName == 'Dr. Aarav Mehta' &&
                  a.timeSlot == 'Tue 16:30',
            ),
        isTrue,
      );

      final result2 = assistant.bookFromAssistant(
        professionalId: 1,
        timeSlot: 'Tue 16:30',
      );
      expect(result2, BookingResult.alreadyBooked);

      // Clean up test appointment
      final bookedIndex = container.read(careControllerProvider).indexWhere(
            (a) =>
                a.professionalName == 'Dr. Aarav Mehta' &&
                a.timeSlot == 'Tue 16:30',
          );
      if (bookedIndex != -1) {
        container.read(careControllerProvider.notifier).cancelAppointment(bookedIndex);
      }

      // Reset chat
      assistant.clearMessages();
      expect(container.read(assistantControllerProvider).length, 1);
    });
  });

  group('Journal Feature Tests', () {
    test('Journal entry creation, search filtering, and deletion', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(journalControllerProvider.notifier);
      final initialCount = container.read(journalControllerProvider).entries.length;

      // Create new entry
      controller.saveEntry(
        mood: Mood.calm,
        text: 'Walked in the evening park with clear mind',
      );

      final afterAdd = container.read(journalControllerProvider);
      expect(afterAdd.entries.length, initialCount + 1);

      // Search query filter
      controller.setSearchQuery('evening park');
      expect(container.read(journalControllerProvider).searchQuery, 'evening park');

      // Delete entry
      final createdEntry = container.read(journalControllerProvider).entries.first;
      controller.deleteEntry(createdEntry.id);
      expect(
        container.read(journalControllerProvider).entries.length,
        initialCount,
      );
    });
  });

  group('Care Feature Tests', () {
    test('Appointments adding, duplicate prevention, and cancellation', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final care = container.read(careControllerProvider.notifier);

      final firstAdd = care.addAppointment(
        const Appointment(
          professionalName: 'Dr. Aarav Mehta',
          timeSlot: 'Tue 10:00',
        ),
      );
      expect(firstAdd, isTrue);

      final duplicateAdd = care.addAppointment(
        const Appointment(
          professionalName: 'Dr. Aarav Mehta',
          timeSlot: 'Tue 10:00',
        ),
      );
      expect(duplicateAdd, isFalse);

      expect(container.read(careControllerProvider).length, 1);
      expect(
        container.read(careControllerProvider).first.professionalName,
        'Dr. Aarav Mehta',
      );

      care.cancelAppointment(0);
      expect(container.read(careControllerProvider).isEmpty, isTrue);
    });
  });

  group('Insights Feature Tests', () {
    test('Month selection and filter cycling', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(insightsControllerProvider.notifier);

      controller.selectMonth(8); // September
      expect(container.read(insightsControllerProvider).selectedMonth, 8);

      controller.cycleFilter();
      expect(container.read(insightsControllerProvider).filter, isNot('All'));

      controller.setTab('journal');
      expect(container.read(insightsControllerProvider).activeTab, 'journal');
    });
  });
}
