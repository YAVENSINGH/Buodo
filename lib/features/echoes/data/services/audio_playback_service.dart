import 'dart:io';
import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

/// Centralized audio playback engine managing a single hardware [AudioPlayer].
/// Ensures only one voice note plays at any time across the entire application.
class AudioPlaybackService {
  AudioPlaybackService({AudioPlayer? player}) : _player = player ?? AudioPlayer() {
    _configureAudioSession();
  }

  final AudioPlayer _player;
  String? _currentEchoId;

  /// Configure OS audio focus for voice/speech playback.
  Future<void> _configureAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
  }

  /// Current playing or loaded echo's ID.
  String? get currentEchoId => _currentEchoId;

  /// Whether audio is actively playing right now.
  bool get isPlaying => _player.playing;

  /// Total duration of the currently loaded audio.
  Duration? get duration => _player.duration;

  /// Live total duration stream.
  Stream<Duration?> get durationStream => _player.durationStream;

  /// Live playback position stream (emits continuously during playback).
  Stream<Duration> get positionStream => _player.positionStream;

  /// Live player state stream (playing, paused, completed, buffering).
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  /// Play an audio file from a local path (or URL if needed later).
  Future<void> play({
    required String echoId,
    required String filePath,
  }) async {
    // 1. If the same echo is already loaded
    if (_currentEchoId == echoId && _player.audioSource != null) {
      // If it already finished playing, rewind to 0:00 before playing again
      if (_player.processingState == ProcessingState.completed) {
        await _player.seek(Duration.zero);
      }
      await _player.play();
      return;
    }

    // 2. Switching to a different echo
    _currentEchoId = echoId;
    await _player.stop();

    final file = File(filePath);
    if (!file.existsSync()) {
      _currentEchoId = null;
      throw FileSystemException('Audio file not found at: $filePath');
    }

    await _player.setFilePath(filePath);
    await _player.play();
  }

  /// Pause current audio playback.
  Future<void> pause() async {
    await _player.pause();
  }

  /// Stop current playback completely and clear active echo ID.
  Future<void> stop() async {
    await _player.stop();
    _currentEchoId = null;
  }

  /// Seek to a specific duration in the audio.
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  /// Clean up native platform player resources.
  Future<void> dispose() async {
    await _player.dispose();
  }
}

/// Riverpod provider for dependency injecting [AudioPlaybackService].
final audioPlaybackServiceProvider = Provider<AudioPlaybackService>((ref) {
  final service = AudioPlaybackService();
  ref.onDispose(() => service.dispose());
  return service;
});
