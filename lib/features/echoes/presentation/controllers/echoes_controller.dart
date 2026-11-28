import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/echoes_repository_impl.dart';
import '../../domain/entities/checkin.dart';
import '../../domain/entities/echo.dart';
import '../../domain/entities/mood.dart';
import '../../domain/repositories/echoes_repository.dart';

// keepAlive: true ensures repository is created ONCE and reused across rebuilds
final echoesRepositoryProvider = Provider<EchoesRepository>((ref) {
  ref.keepAlive();
  return EchoesRepositoryImpl();
});

class EchoesState {
  const EchoesState({
    required this.echoes,
    this.filter = 'All',
    this.todayCheckIn,
    this.isCheckInSkipped = false,
    this.selectedDraftMood,
    this.draftNote = '',
    this.isCheckingIn = false,
  });

  final List<Echo> echoes;
  final String filter;
  final CheckIn? todayCheckIn;
  final bool isCheckInSkipped;
  final Mood? selectedDraftMood;
  final String draftNote;
  final bool isCheckingIn;

  EchoesState copyWith({
    List<Echo>? echoes,
    String? filter,
    CheckIn? todayCheckIn,
    bool? isCheckInSkipped,
    Mood? selectedDraftMood,
    String? draftNote,
    bool? isCheckingIn,
    bool clearDraftMood = false,
  }) {
    return EchoesState(
      echoes: echoes ?? this.echoes,
      filter: filter ?? this.filter,
      todayCheckIn: todayCheckIn ?? this.todayCheckIn,
      isCheckInSkipped: isCheckInSkipped ?? this.isCheckInSkipped,
      selectedDraftMood:
          clearDraftMood ? null : (selectedDraftMood ?? this.selectedDraftMood),
      draftNote: draftNote ?? this.draftNote,
      isCheckingIn: isCheckingIn ?? this.isCheckingIn,
    );
  }
}

class EchoesController extends Notifier<EchoesState> {
  late final EchoesRepository _repo;

  @override
  EchoesState build() {
    _repo = ref.watch(echoesRepositoryProvider);
    return EchoesState(
      echoes: _repo.getEchoes(),
      todayCheckIn: _repo.getTodayCheckIn(),
      isCheckInSkipped: _repo.isCheckInSkipped(),
    );
  }

  void setFilter(String filter) {
    state = state.copyWith(filter: filter);
  }

  void selectDraftMood(Mood mood) {
    if (state.selectedDraftMood == mood) {
      state = state.copyWith(clearDraftMood: true);
    } else {
      state = state.copyWith(selectedDraftMood: mood);
    }
  }

  void setDraftNote(String note) {
    state = state.copyWith(draftNote: note);
  }

  void saveCheckIn() {
    if (state.selectedDraftMood == null) return;
    final checkIn = CheckIn(
      date: DateTime.now(),
      mood: state.selectedDraftMood!,
      note: state.draftNote.trim(),
    );
    _repo.saveCheckIn(checkIn);
    state = state.copyWith(
      todayCheckIn: checkIn,
      isCheckInSkipped: false,
      clearDraftMood: true,
      draftNote: '',
      isCheckingIn: false,
    );
  }

  void skipCheckIn() {
    _repo.setCheckInSkipped(true);
    state = state.copyWith(
      isCheckInSkipped: true,
      clearDraftMood: true,
      draftNote: '',
      isCheckingIn: false,
    );
  }

  void reopenCheckIn() {
    state = state.copyWith(
      isCheckInSkipped: false,
      isCheckingIn: true,
    );
  }

  void toggleReaction(String echoId) {
    _repo.toggleReaction(echoId);
    state = state.copyWith(echoes: _repo.getEchoes());
  }

  void toggleSave(String echoId) {
    _repo.toggleSave(echoId);
    state = state.copyWith(echoes: _repo.getEchoes());
  }

  void blockEcho(String echoId) {
    _repo.blockEcho(echoId);
    state = state.copyWith(echoes: _repo.getEchoes());
  }

  void publishEcho({
    required String title,
    required Mood mood,
    required int durationSeconds,
    required bool isAnon,
    String? audioPath,
    List<double>? waveformBars,
  }) {
    final echo = Echo(
      id: 'm${DateTime.now().millisecondsSinceEpoch}',
      name: isAnon ? 'Anonymous' : 'Krishna',
      isAnon: isAnon,
      title: title,
      mood: mood,
      durationSeconds: durationSeconds,
      timeAgo: 'now',
      isMine: true,
      audioPath: audioPath,
      waveformBars: waveformBars,
    );
    _repo.addEcho(echo);
    state = state.copyWith(
      echoes: _repo.getEchoes(),
      filter: 'All',
    );
  }
}

final echoesControllerProvider =
    NotifierProvider<EchoesController, EchoesState>(EchoesController.new);
