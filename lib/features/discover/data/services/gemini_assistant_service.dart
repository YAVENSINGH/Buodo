import 'dart:async';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../../care/domain/entities/appointment.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/professional.dart';
import 'assistant_action_engine.dart';

/// Connects BUØDO Assistant to Google Gemini 2.5 Flash using structured JSON
/// output, strictly scoped to Appointment Bookings, App Navigation, and
/// non-clinical BUØDO guidance, with instant offline fallback.
class GeminiAssistantService {
  GeminiAssistantService({
    AssistantActionEngine? actionEngine,
    http.Client? httpClient,
    this.apiKeyOverride,
  })  : _actionEngine = actionEngine ?? const AssistantActionEngine(),
        _httpClient = httpClient ?? http.Client();

  final AssistantActionEngine _actionEngine;
  final http.Client _httpClient;
  final String? apiKeyOverride;

  static const String _model = 'gemini-3.8-flash';
  static const Duration _requestTimeout = Duration(seconds: 12);

  String _resolveApiKey() {
    if (apiKeyOverride != null && apiKeyOverride!.trim().isNotEmpty) {
      return apiKeyOverride!.trim();
    }
    const dartDefineKey = String.fromEnvironment('GEMINI_API_KEY');
    if (dartDefineKey.trim().isNotEmpty) {
      return dartDefineKey.trim();
    }
    if (dotenv.isInitialized) {
      final envKey = (dotenv.env['GEMINI_API_KEY'] ?? '').trim();
      if (envKey.isNotEmpty) return envKey;
    }
    // Hardcoded fallback for testing — REMOVE after .env fix
    return '';
  }

  /// Generates an assistant reply using Gemini if configured & online,
  /// falling back seamlessly to [AssistantActionEngine.parseOffline] otherwise.
  Future<ChatMessage> generateReply({
    required String query,
    required List<ChatMessage> history,
    required List<Professional> professionals,
    required List<String> allSlots,
    required List<Appointment> existingAppointments,
  }) async {
    final apiKey = _resolveApiKey();
    print('[GeminiAssistant] apiKey resolved: ${apiKey.isNotEmpty ? "${apiKey.substring(0, 6)}..." : "EMPTY"}');
    if (apiKey.isEmpty) {
      print('[GeminiAssistant] FALLBACK: No API key found');
      return _actionEngine.parseOffline(
        query: query,
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    try {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$apiKey',
      );

      final payload = _buildRequestPayload(
        query: query,
        history: history,
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );

      final response = await _httpClient
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(_requestTimeout);

      print('[GeminiAssistant] HTTP ${response.statusCode}');
      if (response.statusCode < 200 || response.statusCode >= 300) {
        print('[GeminiAssistant] FALLBACK: API error → ${response.body.length > 300 ? response.body.substring(0, 300) : response.body}');
        return _actionEngine.parseOffline(
          query: query,
          professionals: professionals,
          allSlots: allSlots,
          existingAppointments: existingAppointments,
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        return _actionEngine.parseOffline(
          query: query,
          professionals: professionals,
          allSlots: allSlots,
          existingAppointments: existingAppointments,
        );
      }

      final parts = (candidates.first as Map<String, dynamic>)['content']
          ?['parts'] as List<dynamic>?;
      final rawText = parts?.isNotEmpty == true
          ? (parts!.first as Map<String, dynamic>)['text'] as String?
          : null;

      if (rawText == null || rawText.trim().isEmpty) {
        return _actionEngine.parseOffline(
          query: query,
          professionals: professionals,
          allSlots: allSlots,
          existingAppointments: existingAppointments,
        );
      }

      final structured = jsonDecode(rawText) as Map<String, dynamic>;
      final reply = (structured['reply'] as String?)?.trim();
      final intent = structured['intent'] as String?;
      final proIdRaw = structured['professionalId'];
      final proId = proIdRaw is int
          ? proIdRaw
          : (proIdRaw is num ? proIdRaw.toInt() : null);
      final specialtyFilter = structured['specialtyFilter'] as String?;
      final suggestedSlot = structured['suggestedSlot'] as String?;

      if (reply == null || reply.isEmpty) {
        return _actionEngine.parseOffline(
          query: query,
          professionals: professionals,
          allSlots: allSlots,
          existingAppointments: existingAppointments,
        );
      }

      return _actionEngine.buildActionMessage(
        replyText: reply,
        intent: intent == 'none' ? null : intent,
        professionalId: proId,
        specialtyFilter: specialtyFilter,
        suggestedSlot: suggestedSlot,
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    } catch (e) {
      print('[GeminiAssistant] FALLBACK: Exception → $e');
      return _actionEngine.parseOffline(
        query: query,
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }
  }

  Map<String, dynamic> _buildRequestPayload({
    required String query,
    required List<ChatMessage> history,
    required List<Professional> professionals,
    required List<String> allSlots,
    required List<Appointment> existingAppointments,
  }) {
    final proCatalog = professionals.map((p) {
      final free = AssistantActionEngine.availableSlotsFor(
        p.name,
        allSlots,
        existingAppointments,
      );
      return '- ID ${p.id}: ${p.name} (${p.role}) | Specializations: ${p.specializations.join(", ")} | Free Slots: ${free.isEmpty ? "None" : free.join(", ")}';
    }).join('\n');

    final systemPrompt = '''
You are BUØDO Assistant inside the BUØDO emotional wellness app.
Your ONLY responsibilities are:
1. Helping users find professionals and book appointments.
2. Navigating users to app features/screens.
3. Answering brief questions about how BUØDO works.

Strict Boundaries:
- You are NOT a therapist or doctor. NEVER diagnose conditions, prescribe medication, or provide clinical therapy.
- Keep replies warm, calm, concise (1-3 short sentences). Match the user's language (English or Hinglish).
- If the user expresses severe distress or self-harm/crisis, advise contacting local emergency services or a crisis helpline immediately.

Available Professionals & Slots:
$proCatalog

Available App Intents:
- "booking": Use when a specific professional (by name or clear single-match concern) should be booked. Set professionalId (1-4) and optional suggestedSlot matching an exact free slot string above.
- "pros": Use when user wants to browse professionals generally or filter by a specialty (set specialtyFilter to one of: Anxiety, Stress, Sleep, Relationships, Grief, Burnout, Mood).
- "care": View/manage booked appointments in Care tab.
- "profile": Open user profile & privacy/account screen.
- "journal": Open private Journal tab.
- "new_journal": Open composer sheet to write a new journal entry.
- "calm": Open CALM guided breathing exercise in Care.
- "nurish": Open NURISH nourishment tips in Care.
- "echoes": Open Echoes voice notes feed.
- "create_echo": Open sheet to record and post a new Echo voice note.
- "insights": Open Insights mood charts & trends tab.
- "none": No screen action needed (general FAQ or greeting).
''';

    // Include up to last 6 conversation turns starting from the first user message.
    final recentTurns = <Map<String, dynamic>>[];
    final trimmedHistory = history
        .where((m) => !m.isLoading)
        .toList();
    final startIdx =
        trimmedHistory.length > 6 ? trimmedHistory.length - 6 : 0;

    for (final msg in trimmedHistory.sublist(startIdx)) {
      if (recentTurns.isEmpty && !msg.isUser) continue;
      recentTurns.add({
        'role': msg.isUser ? 'user' : 'model',
        'parts': [
          {'text': msg.text},
        ],
      });
    }

    // Ensure the latest query is present as final user turn if not already appended.
    if (recentTurns.isEmpty ||
        recentTurns.last['role'] != 'user' ||
        ((recentTurns.last['parts'] as List).first['text'] != query)) {
      recentTurns.add({
        'role': 'user',
        'parts': [
          {'text': query},
        ],
      });
    }

    return {
      'system_instruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': recentTurns,
      'generationConfig': {
        'temperature': 0.35,
        'maxOutputTokens': 280,
        'responseMimeType': 'application/json',
        'responseSchema': {
          'type': 'OBJECT',
          'properties': {
            'reply': {'type': 'STRING'},
            'intent': {
              'type': 'STRING',
              'enum': [
                'none',
                'booking',
                'pros',
                'care',
                'profile',
                'journal',
                'new_journal',
                'calm',
                'nurish',
                'echoes',
                'create_echo',
                'insights',
              ],
            },
            'professionalId': {'type': 'INTEGER', 'nullable': true},
            'specialtyFilter': {'type': 'STRING', 'nullable': true},
            'suggestedSlot': {'type': 'STRING', 'nullable': true},
          },
          'required': ['reply', 'intent'],
        },
      },
    };
  }
}
