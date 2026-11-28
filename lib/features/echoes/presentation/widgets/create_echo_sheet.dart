import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast_overlay.dart';
import '../../data/services/audio_record_service.dart';
import '../../domain/entities/mood.dart';
import '../controllers/audio_player_controller.dart';
import '../controllers/echoes_controller.dart';
import 'waveform_player_widget.dart';

enum RecordingStage { idle, recording, preview }

class CreateEchoSheet extends ConsumerStatefulWidget {
  const CreateEchoSheet({super.key});

  @override
  ConsumerState<CreateEchoSheet> createState() => _CreateEchoSheetState();
}

class _CreateEchoSheetState extends ConsumerState<CreateEchoSheet>
    with SingleTickerProviderStateMixin {
  RecordingStage _stage = RecordingStage.idle;
  double _elapsedSeconds = 0.0;
  final List<double> _liveBars = [];
  Timer? _recordingTimer;
  late final TextEditingController _captionController;
  bool _isAnon = true;

  String? _recordedPath;
  List<double>? _recordedBars;
  int _recordedDuration = 0;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _captionController = TextEditingController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 0.0, end: 34.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _captionController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final recordService = ref.read(audioRecordServiceProvider);
    final hasPerm = await recordService.hasPermission();
    if (!hasPerm) {
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .show('Microphone permission is required');
      }
      return;
    }

    try {
      await recordService.startRecording();
    } catch (e) {
      if (mounted) {
        ref.read(toastProvider.notifier).show('Failed to start recording');
      }
      return;
    }

    setState(() {
      _stage = RecordingStage.recording;
      _elapsedSeconds = 0.0;
      _liveBars.clear();
      _recordedPath = null;
      _recordedBars = null;
    });

    final random = Random();
    _recordingTimer = Timer.periodic(const Duration(milliseconds: 200), (t) {
      setState(() {
        _elapsedSeconds += 0.2;
        _liveBars.add((15 + random.nextDouble() * 80) / 100.0);
      });
    });
  }

  Future<void> _stopRecording() async {
    _recordingTimer?.cancel();

    final result = await ref.read(audioRecordServiceProvider).stopRecording();
    if (result != null) {
      _recordedPath = result.filePath;
      _recordedDuration = result.durationSeconds;
      _recordedBars = result.waveformBars;
    } else {
      if (_elapsedSeconds < 1.0) _elapsedSeconds = 1.0;
    }

    setState(() {
      _stage = RecordingStage.preview;
    });
  }

  Future<void> _reRecord() async {
    ref.read(audioPlayerControllerProvider.notifier).stop();
    await ref.read(audioRecordServiceProvider).cancelRecording();
    setState(() {
      _stage = RecordingStage.idle;
      _elapsedSeconds = 0.0;
      _liveBars.clear();
      _captionController.clear();
      _recordedPath = null;
      _recordedBars = null;
      _recordedDuration = 0;
    });
  }

  void _publish() {
    final caption = _captionController.text.trim();
    if (caption.isEmpty) {
      ref.read(toastProvider.notifier).show('Add a title or short caption first');
      return;
    }

    final echoesState = ref.read(echoesControllerProvider);
    final mood = echoesState.todayCheckIn?.mood ?? Mood.okay;

    ref.read(echoesControllerProvider.notifier).publishEcho(
          title: caption,
          mood: mood,
          durationSeconds: _recordedDuration > 0
              ? _recordedDuration
              : max(_elapsedSeconds.round(), 1),
          isAnon: _isAnon,
          audioPath: _recordedPath,
          waveformBars: _recordedBars,
        );

    Navigator.pop(context);
    ref.read(toastProvider.notifier).show('Echo shared!');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;

    if (_stage == RecordingStage.idle) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Create Echo', style: AppTypography.sheetTitle),
          const SizedBox(height: 6),
          const Text(
            'Share a short audio note. Tap to start recording.',
            style: AppTypography.bodyMuted,
          ),
          const SizedBox(height: 28),
          Center(
            child: GestureDetector(
              onTap: _startRecording,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: colors.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mic_rounded,
                  size: 50,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Center(
            child: Text('No video. Audio only.', style: AppTypography.caption),
          ),
        ],
      );
    }

    if (_stage == RecordingStage.recording) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Recording…', style: AppTypography.sheetTitle),
          const SizedBox(height: 16),
          Center(
            child: Text(
              DateFormatter.formatDuration(_elapsedSeconds.round()),
              style: AppTypography.recordingTimer,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 60,
            child: Row(
              children: List.generate(38, (index) {
                final barIndex = _liveBars.length - 38 + index;
                final heightFraction = (barIndex >= 0 && barIndex < _liveBars.length)
                    ? _liveBars[barIndex]
                    : 0.15;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.0),
                    child: Align(
                      alignment: Alignment.center,
                      child: Container(
                        height: 60 * heightFraction,
                        decoration: BoxDecoration(
                          color: colors.accent,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    color: colors.accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: colors.accent.withValues(
                            alpha: 0.5 * (1 - _pulseController.value)),
                        spreadRadius: _pulseAnimation.value,
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: child,
                );
              },
              child: IconButton(
                iconSize: 50,
                icon: const Icon(Icons.stop_rounded, color: AppColors.textDark),
                onPressed: _stopRecording,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Center(
            child: Text('Tap to stop', style: AppTypography.caption),
          ),
        ],
      );
    }

    // Preview Stage
    final previewBars = List.generate(38, (i) {
      if (_liveBars.isEmpty) return 0.4;
      final idx = (i / 38 * _liveBars.length).floor().clamp(0, _liveBars.length - 1);
      return _liveBars[idx];
    });

    final previewId = 'preview';
    final previewDuration = max(_elapsedSeconds.round(), 1);
    final playerState = ref.watch(audioPlayerControllerProvider);
    final isPlaying = playerState.isPlaying(previewId);
    final progress = playerState.getProgress(previewId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Preview', style: AppTypography.sheetTitle),
        const SizedBox(height: 16),
        Row(
          children: [
            GestureDetector(
              onTap: () {
                ref
                    .read(audioPlayerControllerProvider.notifier)
                    .play(previewId, previewDuration);
              },
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: AppColors.textDark,
                  size: 26,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: WaveformPlayerWidget(
                echoId: previewId,
                durationSeconds: previewDuration,
                customBars: previewBars,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 40,
              child: Text(
                isPlaying || progress > 0
                    ? DateFormatter.formatDuration(
                        (progress * previewDuration).round())
                    : DateFormatter.formatDuration(previewDuration),
                textAlign: TextAlign.right,
                style: AppTypography.caption,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _captionController,
          hintText: 'Add a title or short caption',
          maxLength: 80,
        ),
        const SizedBox(height: 16),
        const Text('Post as', style: AppTypography.label),
        const SizedBox(height: 8),
        Row(
          children: [
            AppChip(
              label: 'Anonymous',
              isSelected: _isAnon,
              onTap: () => setState(() => _isAnon = true),
            ),
            const SizedBox(width: 8),
            AppChip(
              label: 'Krishna',
              isSelected: !_isAnon,
              onTap: () => setState(() => _isAnon = false),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Echoes are public to the community. Your private journal is never shared.',
          style: AppTypography.bodyMuted,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              flex: 1,
              child: AppPillButton(
                label: 'Re-record',
                variant: AppPillButtonVariant.ghost,
                onPressed: _reRecord,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: AppPillButton(
                label: 'Publish',
                onPressed: _publish,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
