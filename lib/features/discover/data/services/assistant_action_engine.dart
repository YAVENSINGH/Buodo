import '../../../care/domain/entities/appointment.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/professional.dart';

/// Deterministic intent parser and action validator for BUØDO Assistant.
///
/// Serves both as an instant offline fallback engine and as the validator that
/// ensures AI-proposed doctor IDs, filters, and unbooked slots match real app data.
class AssistantActionEngine {
  const AssistantActionEngine();

  static const Map<String, String> _navLabels = {
    'care': 'Open Care & Appointments',
    'profile': 'Open Profile',
    'journal': 'Open Journal',
    'new_journal': 'Write a Journal Entry',
    'calm': 'Start CALM Breathing',
    'nurish': 'Open NURISH',
    'echoes': 'Go to Echoes',
    'create_echo': 'Record an Echo',
    'insights': 'Open Insights',
  };

  /// Maps raw intent metadata into a validated [ChatMessage] backed by live data.
  ChatMessage buildActionMessage({
    required String replyText,
    required String? intent,
    int? professionalId,
    String? specialtyFilter,
    String? suggestedSlot,
    required List<Professional> professionals,
    required List<String> allSlots,
    required List<Appointment> existingAppointments,
  }) {
    if (intent == 'booking' && professionalId != null) {
      final pro = findProfessionalById(professionals, professionalId);
      if (pro != null) {
        final freeSlots = availableSlotsFor(
          pro.name,
          allSlots,
          existingAppointments,
        );
        final validSlot =
            suggestedSlot != null && freeSlots.contains(suggestedSlot)
                ? suggestedSlot
                : null;

        if (freeSlots.isEmpty) {
          return ChatMessage(
            isUser: false,
            text:
                '$replyText\nAll current slots for ${pro.name} are already booked in Care.',
            actionTarget: 'care',
            actionLabel: 'View Appointments',
          );
        }

        return ChatMessage(
          isUser: false,
          text: replyText,
          actionTarget: 'booking',
          actionLabel: validSlot != null
              ? 'Confirm $validSlot · ${pro.name}'
              : 'Book with ${pro.name}',
          professionalId: pro.id,
          suggestedSlot: validSlot,
          availableSlots: freeSlots,
        );
      }
    }

    if (intent == 'pros') {
      final validFilter = _normalizeFilter(specialtyFilter);
      return ChatMessage(
        isUser: false,
        text: replyText,
        actionTarget: 'pros',
        actionLabel: validFilter != null
            ? 'Show $validFilter specialists'
            : 'Show professionals',
        specialtyFilter: validFilter,
      );
    }

    if (intent != null && _navLabels.containsKey(intent)) {
      return ChatMessage(
        isUser: false,
        text: replyText,
        actionTarget: intent,
        actionLabel: _navLabels[intent],
      );
    }

    return ChatMessage(isUser: false, text: replyText);
  }

  /// Parses [query] offline without network access.
  ChatMessage parseOffline({
    required String query,
    required List<Professional> professionals,
    required List<String> allSlots,
    required List<Appointment> existingAppointments,
  }) {
    final lower = query.toLowerCase().trim();

    if (RegExp(
      r'(my|show|view|check|cancel|see).*(appointment|booking)|appointments|bookings|open care|go to care',
    ).hasMatch(lower)) {
      return buildActionMessage(
        replyText:
            'You can view or manage all your booked consultations inside Care.',
        intent: 'care',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'profile|account|settings|privacy').hasMatch(lower)) {
      return buildActionMessage(
        replyText: 'You can check your profile and privacy info anytime.',
        intent: 'profile',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(
      r'(write|new|create|add).*(journal|diary|entry)|diary likh|entry likh',
    ).hasMatch(lower)) {
      return buildActionMessage(
        replyText:
            'Your journal is completely private on your device. Want to start writing?',
        intent: 'new_journal',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(
      r'(record|create|new|post|share).*(echo|voice|awaaz)|awaaz record',
    ).hasMatch(lower)) {
      return buildActionMessage(
        replyText:
            'You can record an anonymous or named voice note in Echoes.',
        intent: 'create_echo',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    final slotHint = _matchSlotHint(lower, allSlots);
    final matchedPro = _matchDoctorByName(lower, professionals);
    if (matchedPro != null) {
      return buildActionMessage(
        replyText:
            '${matchedPro.name} (${matchedPro.role}) is available. Pick a slot below or open the booking sheet.',
        intent: 'booking',
        professionalId: matchedPro.id,
        suggestedSlot: slotHint,
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'sleep|neend|insomnia').hasMatch(lower)) {
      return buildActionMessage(
        replyText:
            'Dr. Kavya Iyer focuses on Sleep and Mood. Would you like to book a consultation?',
        intent: 'booking',
        professionalId: 3,
        suggestedSlot: slotHint,
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'anxiety|anxious|panic|ghabrahat').hasMatch(lower)) {
      return buildActionMessage(
        replyText:
            'Dr. Aarav Mehta works with Anxiety and Stress. Here are the open slots.',
        intent: 'booking',
        professionalId: 1,
        suggestedSlot: slotHint,
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'relationship|grief|breakup|loss').hasMatch(lower)) {
      return buildActionMessage(
        replyText:
            'Nisha Rao specializes in Relationships and Grief counselling.',
        intent: 'booking',
        professionalId: 2,
        suggestedSlot: slotHint,
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'burnout|work|exhausted|thakan').hasMatch(lower)) {
      return buildActionMessage(
        replyText: 'Rohan Das specializes in Stress and Burnout.',
        intent: 'booking',
        professionalId: 4,
        suggestedSlot: slotHint,
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'stress|tension').hasMatch(lower)) {
      return buildActionMessage(
        replyText:
            'Both Dr. Aarav Mehta and Rohan Das support Stress concerns. I can filter the list for you.',
        intent: 'pros',
        specialtyFilter: 'Stress',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(
      r'therap|doctor|professional|counsel|psycholog|psychiat|book|appointment|slot',
    ).hasMatch(lower)) {
      return buildActionMessage(
        replyText:
            'You can browse professionals below by specialization, or tell me which doctor or concern you have in mind.',
        intent: 'pros',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'journal|diary').hasMatch(lower)) {
      return buildActionMessage(
        replyText: 'Your journal is private. Entries never appear in Echoes.',
        intent: 'journal',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'calm|breath|saans|relax').hasMatch(lower)) {
      return buildActionMessage(
        replyText: 'CALM is a short guided breathing exercise inside Care.',
        intent: 'calm',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'nurish|food|eat|water|paani').hasMatch(lower)) {
      return buildActionMessage(
        replyText: 'NURISH has gentle, everyday nourishment ideas inside Care.',
        intent: 'nurish',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'echo|audio|voice|feed|sunna').hasMatch(lower)) {
      return buildActionMessage(
        replyText:
            'Echoes lets you listen to or share short voice notes anonymously or with your name.',
        intent: 'echoes',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    if (RegExp(r'mood|insight|chart|pattern|graph').hasMatch(lower)) {
      return buildActionMessage(
        replyText:
            'Insights shows a descriptive monthly summary of your check-ins and journal entries.',
        intent: 'insights',
        professionals: professionals,
        allSlots: allSlots,
        existingAppointments: existingAppointments,
      );
    }

    return const ChatMessage(
      isUser: false,
      text:
          'I can help you book consultations or navigate anywhere in BUØDO. Try asking to book a doctor or open Journal, CALM, Care, or Echoes. If you are in crisis, please contact local emergency services.',
    );
  }

  static Professional? findProfessionalById(
    List<Professional> pros,
    int? id,
  ) {
    if (id == null) return null;
    for (final p in pros) {
      if (p.id == id) return p;
    }
    return null;
  }

  static List<String> availableSlotsFor(
    String proName,
    List<String> allSlots,
    List<Appointment> existingAppointments,
  ) {
    return allSlots.where((slot) {
      final isBooked = existingAppointments.any(
        (a) => a.professionalName == proName && a.timeSlot == slot,
      );
      return !isBooked;
    }).toList();
  }

  String? _normalizeFilter(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    const valid = [
      'Anxiety',
      'Stress',
      'Sleep',
      'Relationships',
      'Grief',
      'Burnout',
      'Mood',
    ];
    for (final v in valid) {
      if (v.toLowerCase() == raw.trim().toLowerCase()) return v;
    }
    return null;
  }

  Professional? _matchDoctorByName(String lower, List<Professional> pros) {
    for (final pro in pros) {
      final parts = pro.name
          .toLowerCase()
          .replaceAll('dr.', '')
          .trim()
          .split(RegExp(r'\s+'));
      for (final part in parts) {
        if (part.length >= 3 && lower.contains(part)) {
          return pro;
        }
      }
    }
    return null;
  }

  String? _matchSlotHint(String lower, List<String> allSlots) {
    for (final slot in allSlots) {
      final sLower = slot.toLowerCase();
      final parts = sLower.split(' ');
      final day = parts.first;
      final time = parts.last;
      final hour = time.split(':').first;
      if (lower.contains(sLower) ||
          (lower.contains(day) &&
              (lower.contains(time) || lower.contains(hour)))) {
        return slot;
      }
    }
    return null;
  }
}
