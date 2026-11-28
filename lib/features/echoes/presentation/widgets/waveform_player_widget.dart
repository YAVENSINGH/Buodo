import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/utils/waveform_generator.dart';
import '../controllers/audio_player_controller.dart';

class WaveformPlayerWidget extends ConsumerWidget {
  const WaveformPlayerWidget({
    super.key,
    required this.echoId,
    required this.durationSeconds,
    this.customBars,
    this.audioPath,
    this.height = 44.0,
    this.interactive = true,
  });

  final String echoId;
  final int durationSeconds;
  final List<double>? customBars;
  final String? audioPath;
  final double height;
  final bool interactive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.buodoColors;
    final playerState = ref.watch(audioPlayerControllerProvider);
    final progress = playerState.getProgress(echoId);
    final bars = customBars ?? WaveformGenerator.generateBars(echoId);

    void handleSeek(Offset localPosition, double width) {
      if (!interactive || width <= 0) return;
      final fraction = (localPosition.dx / width).clamp(0.0, 0.99);
      ref
          .read(audioPlayerControllerProvider.notifier)
          .seek(echoId, fraction, durationSeconds, audioPath: audioPath);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalBars = bars.length;
        final activeBarsCount = (progress * totalBars).round();

        final content = SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(totalBars, (index) {
              final isBarActive = index < activeBarsCount;
              final barHeightFraction = bars[index];

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.0),
                  child: Align(
                    alignment: Alignment.center,
                    child: Container(
                      height: height * barHeightFraction,
                      decoration: BoxDecoration(
                        color: isBarActive ? colors.accent : AppColors.waveformInactive,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );

        if (!interactive) return content;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) =>
              handleSeek(details.localPosition, constraints.maxWidth),
          onHorizontalDragUpdate: (details) =>
              handleSeek(details.localPosition, constraints.maxWidth),
          child: content,
        );
      },
    );
  }
}
