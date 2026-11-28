import '../../domain/entities/chat_message.dart';
import '../../domain/entities/professional.dart';
import '../../domain/repositories/discover_repository.dart';

class DiscoverRepositoryImpl implements DiscoverRepository {
  DiscoverRepositoryImpl() {
    _initSeed();
  }

  static const ChatMessage _welcomeMessage = ChatMessage(
    isUser: false,
    text:
        'Hi! I can help you book appointments with professionals or navigate anywhere in BUØDO. I cannot diagnose or provide clinical therapy.',
  );

  final List<Professional> _professionals = [];
  final List<String> _slots = [
    'Tue 10:00',
    'Tue 16:30',
    'Wed 11:00',
    'Thu 18:00',
  ];
  final List<ChatMessage> _messages = [];

  void _initSeed() {
    _professionals.addAll([
      const Professional(
        id: 1,
        name: 'Dr. Aarav Mehta',
        role: 'Clinical psychologist',
        specializations: ['Anxiety', 'Stress'],
      ),
      const Professional(
        id: 2,
        name: 'Nisha Rao',
        role: 'Counsellor',
        specializations: ['Relationships', 'Grief'],
      ),
      const Professional(
        id: 3,
        name: 'Dr. Kavya Iyer',
        role: 'Psychiatrist',
        specializations: ['Sleep', 'Mood'],
      ),
      const Professional(
        id: 4,
        name: 'Rohan Das',
        role: 'Therapist',
        specializations: ['Stress', 'Burnout'],
      ),
    ]);

    _messages.add(_welcomeMessage);
  }

  @override
  List<Professional> getProfessionals() => List.unmodifiable(_professionals);

  @override
  void toggleSaveProfessional(int id) {
    final index = _professionals.indexWhere((p) => p.id == id);
    if (index != -1) {
      final current = _professionals[index];
      _professionals[index] = current.copyWith(isSaved: !current.isSaved);
    }
  }

  @override
  List<String> getSlots() => List.unmodifiable(_slots);

  @override
  List<ChatMessage> getMessages() => List.unmodifiable(_messages);

  @override
  void addMessage(ChatMessage message) {
    _messages.add(message);
  }

  @override
  void clearMessages() {
    _messages
      ..clear()
      ..add(_welcomeMessage);
  }
}
