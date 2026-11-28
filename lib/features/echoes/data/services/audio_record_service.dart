import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

/// Result object returned when a voice recording finishes.
class AudioRecordingResult {
  const AudioRecordingResult({
    required this.filePath,
    required this.durationSeconds,
    required this.waveformBars,
  });

  final String filePath;
  final int durationSeconds;
  final List<double> waveformBars;
}

/// Service handling raw microphone voice recording and
/// downsampling captured audio amplitudes into normalized waveform bars.
class AudioRecordService {
  AudioRecordService({AudioRecorder? recorder})
      : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;
  StreamSubscription<Amplitude>? _amplitudeSubscription;
  final StreamController<double> _liveAmplitudeController =
  StreamController<double>.broadcast();

  final List<double> _rawAmplitudes = [];
  DateTime? _recordingStartTime;

  /// Number of waveform bars expected by BUØDO UI layout.
  static const int targetBarCount = 38;

  /// Broadcast stream emitting normalized live amplitude (0.18 - 0.98) for recording UI.
  Stream<double> get liveAmplitudeStream => _liveAmplitudeController.stream;

  /// Check and request microphone permission.
  Future<bool> hasPermission() async {
    final status = await Permission.microphone.status;
    if (status.isGranted) return true;

    final requestStatus = await Permission.microphone.request();
    return requestStatus.isGranted;
  }

  /// Whether the recorder is currently actively recording.
  Future<bool> isRecording() => _recorder.isRecording();

  /// Start recording voice to a temporary .m4a file.
  Future<void> startRecording() async {
    final permitted = await hasPermission();
    if (!permitted) {
      throw Exception('Microphone permission not granted');
    }

    // Stop any lingering recording safely before starting a new one
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }

    await _amplitudeSubscription?.cancel();
    _rawAmplitudes.clear();

    final tempDir = await getTemporaryDirectory();
    final fileName = 'echo_${DateTime.now().millisecondsSinceEpoch}.m4a';
    final filePath = '${tempDir.path}/$fileName';

    const config = RecordConfig(
      encoder: AudioEncoder.aacLc,
      bitRate: 128000,
      sampleRate: 44100,
      noiseSuppress: true,
      echoCancel: true,
    );

    _recordingStartTime = DateTime.now();

    await _recorder.start(config, path: filePath);

    // Collect amplitude every 100ms for accurate waveform visualization
    _amplitudeSubscription = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 100))
        .listen((amplitude) {
      final db = amplitude.current;
      _rawAmplitudes.add(db);

      // Emit normalized value (0.18 to 0.98) for live recording wave animation
      if (!_liveAmplitudeController.isClosed) {
        final safeDb = (db.isNaN || db.isInfinite) ? -60.0 : db.clamp(-60.0, 0.0);
        final linear = (safeDb + 60.0) / 60.0;
        final normalized = (0.18 + (linear * 0.80)).clamp(0.18, 0.98);
        _liveAmplitudeController.add(normalized);
      }
    });
  }

  /// Stop recording, release listeners, and return the [AudioRecordingResult].
  Future<AudioRecordingResult?> stopRecording() async {
    await _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;

    if (!await _recorder.isRecording()) {
      _rawAmplitudes.clear();
      _recordingStartTime = null;
      return null;
    }

    final path = await _recorder.stop();
    if (path == null || !File(path).existsSync()) {
      _rawAmplitudes.clear();
      _recordingStartTime = null;
      return null;
    }

    final durationSeconds = _recordingStartTime != null
        ? math.max(1, DateTime.now().difference(_recordingStartTime!).inSeconds)
        : 1;

    final waveformBars = _downsampleToBars(_rawAmplitudes, targetBarCount);

    _rawAmplitudes.clear();
    _recordingStartTime = null;

    return AudioRecordingResult(
      filePath: path,
      durationSeconds: durationSeconds,
      waveformBars: waveformBars,
    );
  }

  /// Cancel and delete currently active recording safely.
  Future<void> cancelRecording() async {
    await _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;

    if (await _recorder.isRecording()) {
      final path = await _recorder.stop();
      if (path != null) {
        final file = File(path);
        if (file.existsSync()) {
          try {
            await file.delete();
          } catch (_) {}
        }
      }
    }

    _rawAmplitudes.clear();
    _recordingStartTime = null;
  }

  /// Downsample raw amplitude samples (-160dB to 0dB) into exactly [count] normalized bars (0.18 to 0.98)
  /// matching BUØDO design system.
  List<double> _downsampleToBars(List<double> rawDecibels, int count) {
    if (rawDecibels.isEmpty) {
      return List.filled(count, 0.25);
    }

    final linearAmplitudes = rawDecibels.map((db) {
      if (db.isNaN || db.isInfinite) return 0.0;
      final clamped = db.clamp(-60.0, 0.0);
      return (clamped + 60.0) / 60.0;
    }).toList();

    final result = <double>[];
    final chunkSize = linearAmplitudes.length / count;

    for (int i = 0; i < count; i++) {
      final start = (i * chunkSize).floor();
      final end = math.min(((i + 1) * chunkSize).ceil(), linearAmplitudes.length);

      if (start >= linearAmplitudes.length) {
        result.add(0.2);
        continue;
      }

      final sublist = linearAmplitudes.sublist(start, math.max(start + 1, end));
      final avg = sublist.reduce((a, b) => a + b) / sublist.length;

      // Scale to [0.18, 0.98] to maintain aesthetic waveform heights in UI
      final normalized = (0.18 + (avg * 0.80)).clamp(0.18, 0.98);
      result.add(double.parse(normalized.toStringAsFixed(2)));
    }

    return result;
  }

  /// Dispose recorder resources.
  Future<void> dispose() async {
    await _amplitudeSubscription?.cancel();
    await _liveAmplitudeController.close();
    await _recorder.dispose();
  }
}

/// Riverpod provider for dependency injecting [AudioRecordService].
final audioRecordServiceProvider = Provider<AudioRecordService>((ref) {
  final service = AudioRecordService();
  ref.onDispose(() => service.dispose());
  return service;
});
