import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../care/domain/entities/appointment.dart';
import '../../../care/presentation/controllers/care_controller.dart';
import '../../data/repositories/discover_repository_impl.dart';
import '../../data/services/assistant_action_engine.dart';
import '../../data/services/gemini_assistant_service.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/professional.dart';
import '../../domain/repositories/discover_repository.dart';

enum BookingResult { booked, alreadyBooked, professionalNotFound }

final discoverRepositoryProvider = Provider<DiscoverRepository>((ref) {
  ref.keepAlive();
  return DiscoverRepositoryImpl();
});

final geminiAssistantServiceProvider = Provider<GeminiAssistantService>((ref) {
  ref.keepAlive();
  return GeminiAssistantService();
});

class DiscoverState {
  const DiscoverState({
    required this.professionals,
    required this.slots,
    this.filter = 'All',
  });

  final List<Professional> professionals;
  final List<String> slots;
  final String filter;

  DiscoverState copyWith({
    List<Professional>? professionals,
    List<String>? slots,
    String? filter,
  }) {
    return DiscoverState(
      professionals: professionals ?? this.professionals,
      slots: slots ?? this.slots,
      filter: filter ?? this.filter,
    );
  }
}

class DiscoverController extends Notifier<DiscoverState> {
  late final DiscoverRepository _repo;

  @override
  DiscoverState build() {
    _repo = ref.watch(discoverRepositoryProvider);
    return DiscoverState(
      professionals: _repo.getProfessionals(),
      slots: _repo.getSlots(),
    );
  }

  void setFilter(String filter) {
    state = state.copyWith(filter: filter);
  }

  void toggleSave(int id) {
    _repo.toggleSaveProfessional(id);
    state = state.copyWith(professionals: _repo.getProfessionals());
  }
}

final discoverControllerProvider =
    NotifierProvider<DiscoverController, DiscoverState>(DiscoverController.new);

class AssistantController extends Notifier<List<ChatMessage>> {
  late final DiscoverRepository _repo;
  bool _isSending = false;
  bool _disposed = false;

  @override
  List<ChatMessage> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _repo = ref.watch(discoverRepositoryProvider);
    return _repo.getMessages();
  }

  Future<void> sendMessage(String query) async {
    final text = query.trim();
    if (text.isEmpty || _isSending) return;

    _isSending = true;
    try {
      final userMsg = ChatMessage(isUser: true, text: text);
      _repo.addMessage(userMsg);

      final history = _repo.getMessages();
      state = [
        ...history,
        const ChatMessage(isUser: false, text: '', isLoading: true),
      ];

      final service = ref.read(geminiAssistantServiceProvider);
      final existingAppointments = ref.read(careControllerProvider);

      final botReply = await service.generateReply(
        query: text,
        history: history,
        professionals: _repo.getProfessionals(),
        allSlots: _repo.getSlots(),
        existingAppointments: existingAppointments,
      );

      _repo.addMessage(botReply);
      if (!_disposed) {
        state = _repo.getMessages();
      }
    } finally {
      _isSending = false;
    }
  }

  BookingResult bookFromAssistant({
    required int professionalId,
    required String timeSlot,
  }) {
    final pro = AssistantActionEngine.findProfessionalById(
      _repo.getProfessionals(),
      professionalId,
    );
    if (pro == null) {
      return BookingResult.professionalNotFound;
    }

    final added = ref.read(careControllerProvider.notifier).addAppointment(
          Appointment(
            professionalName: pro.name,
            timeSlot: timeSlot,
          ),
        );

    if (!added) {
      return BookingResult.alreadyBooked;
    }

    _repo.addMessage(
      ChatMessage(
        isUser: false,
        text: 'Booked your consultation with ${pro.name} for $timeSlot.',
        actionTarget: 'care',
        actionLabel: 'View in Care',
      ),
    );
    state = _repo.getMessages();
    return BookingResult.booked;
  }

  void clearMessages() {
    if (_isSending) return;
    _repo.clearMessages();
    state = _repo.getMessages();
  }
}

final assistantControllerProvider =
    NotifierProvider<AssistantController, List<ChatMessage>>(
        AssistantController.new);
