import 'dart:convert';

import 'package:buodo/features/care/domain/entities/appointment.dart';
import 'package:buodo/features/discover/data/services/assistant_action_engine.dart';
import 'package:buodo/features/discover/data/services/gemini_assistant_service.dart';
import 'package:buodo/features/discover/domain/entities/professional.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const engine = AssistantActionEngine();

  const pros = [
    Professional(
      id: 1,
      name: 'Dr. Aarav Mehta',
      role: 'Clinical psychologist',
      specializations: ['Anxiety', 'Stress'],
    ),
    Professional(
      id: 2,
      name: 'Nisha Rao',
      role: 'Counsellor',
      specializations: ['Relationships', 'Grief'],
    ),
    Professional(
      id: 3,
      name: 'Dr. Kavya Iyer',
      role: 'Psychiatrist',
      specializations: ['Sleep', 'Mood'],
    ),
    Professional(
      id: 4,
      name: 'Rohan Das',
      role: 'Therapist',
      specializations: ['Stress', 'Burnout'],
    ),
  ];

  const slots = ['Tue 10:00', 'Tue 16:30', 'Wed 11:00', 'Thu 18:00'];

  group('AssistantActionEngine Tests', () {
    test('Matches specific doctor and suggested slot cleanly', () {
      final msg = engine.parseOffline(
        query: 'Book Dr. Aarav for Tue 10:00',
        professionals: pros,
        allSlots: slots,
        existingAppointments: const [],
      );

      expect(msg.actionTarget, 'booking');
      expect(msg.professionalId, 1);
      expect(msg.suggestedSlot, 'Tue 10:00');
      expect(msg.availableSlots, slots);
    });

    test('Filters out already-booked slots and clears booked suggestion', () {
      final msg = engine.parseOffline(
        query: 'Book Dr. Aarav Tue 10:00',
        professionals: pros,
        allSlots: slots,
        existingAppointments: const [
          Appointment(professionalName: 'Dr. Aarav Mehta', timeSlot: 'Tue 10:00'),
        ],
      );

      expect(msg.actionTarget, 'booking');
      expect(msg.professionalId, 1);
      expect(msg.suggestedSlot, isNull);
      expect(msg.availableSlots, isNot(contains('Tue 10:00')));
      expect(msg.availableSlots?.length, 3);
    });

    test('Routes to Care when all slots for a doctor are booked', () {
      final allBooked = slots
          .map(
            (s) => Appointment(
              professionalName: 'Dr. Aarav Mehta',
              timeSlot: s,
            ),
          )
          .toList();

      final msg = engine.parseOffline(
        query: 'Book Dr. Aarav',
        professionals: pros,
        allSlots: slots,
        existingAppointments: allBooked,
      );

      expect(msg.actionTarget, 'care');
    });

    test('Matches concerns to specialists or filtered pros list', () {
      final sleepMsg = engine.parseOffline(
        query: 'I cannot sleep at night',
        professionals: pros,
        allSlots: slots,
        existingAppointments: const [],
      );
      expect(sleepMsg.actionTarget, 'booking');
      expect(sleepMsg.professionalId, 3);

      final burnoutMsg = engine.parseOffline(
        query: 'Too much work burnout lately',
        professionals: pros,
        allSlots: slots,
        existingAppointments: const [],
      );
      expect(burnoutMsg.actionTarget, 'booking');
      expect(burnoutMsg.professionalId, 4);

      final stressMsg = engine.parseOffline(
        query: 'I have so much stress',
        professionals: pros,
        allSlots: slots,
        existingAppointments: const [],
      );
      expect(stressMsg.actionTarget, 'pros');
      expect(stressMsg.specialtyFilter, 'Stress');
    });

    test('Routes generic booking query to professionals list', () {
      final msg = engine.parseOffline(
        query: 'I want to book an appointment',
        professionals: pros,
        allSlots: slots,
        existingAppointments: const [],
      );

      expect(msg.actionTarget, 'pros');
      expect(msg.specialtyFilter, isNull);
    });

    test('Supports all app navigation intents', () {
      final cases = <String, String>{
        'Show my appointments': 'care',
        'Open profile settings': 'profile',
        'Write a journal entry': 'new_journal',
        'Open my journal': 'journal',
        'Help me breathe and calm down': 'calm',
        'Show nurish food tips': 'nurish',
        'Record a new echo voice note': 'create_echo',
        'Go to echoes feed': 'echoes',
        'Show my mood chart insights': 'insights',
      };

      cases.forEach((query, expectedTarget) {
        final msg = engine.parseOffline(
          query: query,
          professionals: pros,
          allSlots: slots,
          existingAppointments: const [],
        );
        expect(msg.actionTarget, expectedTarget, reason: 'Failed for: $query');
      });
    });
  });

  group('GeminiAssistantService Tests', () {
    test('Parses valid Gemini JSON response and excludes booked slots',
        () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {
                      'text': jsonEncode({
                        'reply':
                            'Dr. Kavya Iyer can help with sleep concerns. Pick a slot below.',
                        'intent': 'booking',
                        'professionalId': 3,
                        'specialtyFilter': null,
                        'suggestedSlot': 'Wed 11:00',
                      }),
                    },
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final service = GeminiAssistantService(
        httpClient: mockClient,
        apiKeyOverride: 'test-key',
      );

      final reply = await service.generateReply(
        query: 'Neend nahi aati',
        history: const [],
        professionals: pros,
        allSlots: slots,
        existingAppointments: const [
          Appointment(professionalName: 'Dr. Kavya Iyer', timeSlot: 'Tue 10:00'),
        ],
      );

      expect(reply.actionTarget, 'booking');
      expect(reply.professionalId, 3);
      expect(reply.suggestedSlot, 'Wed 11:00');
      expect(reply.availableSlots, isNot(contains('Tue 10:00')));
    });

    test('Falls back cleanly to offline parser when API fails', () async {
      final failingClient = MockClient((request) async {
        return http.Response('{"error": "Server error"}', 500);
      });

      final service = GeminiAssistantService(
        httpClient: failingClient,
        apiKeyOverride: 'test-key',
      );

      final reply = await service.generateReply(
        query: 'Open my journal',
        history: const [],
        professionals: pros,
        allSlots: slots,
        existingAppointments: const [],
      );

      expect(reply.actionTarget, 'journal');
    });
  });
}
