import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../data/services/audio_playback_service.dart';

class AudioPlayerState {
  const AudioPlayerState({
    this.playingId,
    this.progressMap = const {},
  });

  final String? playingId;
  final Map<String, double> progressMap;

  double getProgress(String id) => progressMap[id] ?? 0.0;
  bool isPlaying(String id) => playingId == id;

  AudioPlayerState copyWith({
    String? playingId,
    Map<String, double>? progressMap,
    bool clearPlayingId = false,
  }) {
    return AudioPlayerState(
      playingId: clearPlayingId ? null : (playingId ?? this.playingId),
      progressMap: progressMap ?? this.progressMap,
    );
  }
}

class AudioPlayerController extends Notifier<AudioPlayerState> {
  late final AudioPlaybackService _playbackService;
  StreamSubscription? _posSub;
  StreamSubscription? _playerStateSub;
  Timer? _mockTimer;

  @override
  AudioPlayerState build() {
    _playbackService = ref.watch(audioPlaybackServiceProvider);

    ref.onDispose(() {
      _mockTimer?.cancel();
      _posSub?.cancel();
      _playerStateSub?.cancel();
    });

    return const AudioPlayerState();
  }

  Future<void> play(String id, int durationSeconds, {String? audioPath}) async {
    // If tapping the already-playing item, pause it
    if (state.playingId == id) {
      await _playbackService.pause();
      _mockTimer?.cancel();
      _playerStateSub?.cancel();
      state = state.copyWith(clearPlayingId: true);
      return;
    }

    _mockTimer?.cancel();
    _playerStateSub?.cancel();
    final newMap = Map<String, double>.from(state.progressMap);
    if (!newMap.containsKey(id) || (newMap[id] ?? 0) >= 0.99) {
      newMap[id] = 0.0;
    }

    state = state.copyWith(playingId: id, progressMap: newMap);

    // Real recorded audio file playback
    if (audioPath != null && audioPath.isNotEmpty) {
      try {
        await _playbackService.play(echoId: id, filePath: audioPath);

        _posSub?.cancel();
        _playerStateSub?.cancel();

        // 1. Listen to audio completion event from just_audio
        _playerStateSub =
            _playbackService.playerStateStream.listen((playerState) {
          if (state.playingId == id &&
              playerState.processingState == ProcessingState.completed) {
            final updated = Map<String, double>.from(state.progressMap);
            updated[id] = 0.0;
            state = state.copyWith(clearPlayingId: true, progressMap: updated);
          }
        });

        // 2. Listen to position stream for live waveform progress
        _posSub = _playbackService.positionStream.listen((position) {
          if (state.playingId == id) {
            final realDurationMillis =
                _playbackService.duration?.inMilliseconds;
            final effectiveDurMillis =
                (realDurationMillis != null && realDurationMillis > 0)
                    ? realDurationMillis
                    : (durationSeconds <= 0 ? 1000 : durationSeconds * 1000);

            final fraction = (position.inMilliseconds / effectiveDurMillis)
                .clamp(0.0, 1.0);

            final updated = Map<String, double>.from(state.progressMap);
            updated[id] = fraction;

            if (fraction >= 0.99) {
              updated[id] = 0.0;
              state = state.copyWith(clearPlayingId: true, progressMap: updated);
            } else {
              state = state.copyWith(progressMap: updated);
            }
          }
        });
        return;
      } catch (e) {
        // Fallback to simulation if file is unreadable
      }
    }

    // Fallback simulation for prototype/seed echoes without audio files
    _startMockPlayback(id, durationSeconds);
  }

  Future<void> seek(String id, double fraction, int durationSeconds,
      {String? audioPath}) async {
    final clamped = fraction.clamp(0.0, 0.99);
    final newMap = Map<String, double>.from(state.progressMap);
    newMap[id] = clamped;

    if (audioPath != null && audioPath.isNotEmpty && state.playingId == id) {
      final seekMillis = (clamped * durationSeconds * 1000).round();
      await _playbackService.seek(Duration(milliseconds: seekMillis));
    }

    if (state.playingId != id) {
      state = state.copyWith(playingId: id, progressMap: newMap);
      await play(id, durationSeconds, audioPath: audioPath);
    } else {
      state = state.copyWith(progressMap: newMap);
    }
  }

  Future<void> stop() async {
    _mockTimer?.cancel();
    _posSub?.cancel();
    _playerStateSub?.cancel();
    await _playbackService.stop();
    state = state.copyWith(clearPlayingId: true);
  }

  void _startMockPlayback(String id, int durationSeconds) {
    final effectiveDur = durationSeconds <= 0 ? 1 : durationSeconds;
    _mockTimer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      final current = state.progressMap[id] ?? 0.0;
      final next = current + (0.1 / effectiveDur);

      if (next >= 1.0) {
        _mockTimer?.cancel();
        final updatedMap = Map<String, double>.from(state.progressMap);
        updatedMap[id] = 0.0;
        state = state.copyWith(clearPlayingId: true, progressMap: updatedMap);
      } else {
        final updatedMap = Map<String, double>.from(state.progressMap);
        updatedMap[id] = next;
        state = state.copyWith(progressMap: updatedMap);
      }
    });
  }
}

final audioPlayerControllerProvider =
    NotifierProvider<AudioPlayerController, AudioPlayerState>(
        AudioPlayerController.new);
