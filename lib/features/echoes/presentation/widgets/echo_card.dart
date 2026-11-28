import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_modal_sheet.dart';
import '../../../../core/widgets/app_toast_overlay.dart';
import '../../domain/entities/echo.dart';
import '../controllers/audio_player_controller.dart';
import '../controllers/echoes_controller.dart';
import 'waveform_player_widget.dart';

class EchoCard extends ConsumerWidget {
  const EchoCard({
    super.key,
    required this.echo,
  });

  final Echo echo;

  void _showMoreMenu(BuildContext context, WidgetRef ref) {
    showAppModalSheet(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Echo options', style: AppTypography.sheetTitle),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              echo.isSaved ? Icons.bookmark_remove_rounded : Icons.bookmark_add_rounded,
              color: context.buodoColors.textMuted,
            ),
            title: Text(
              echo.isSaved ? 'Remove from saved' : 'Save for later',
              style: AppTypography.itemTitle,
            ),
            onTap: () {
              Navigator.pop(context);
              ref.read(echoesControllerProvider.notifier).toggleSave(echo.id);
              ref
                  .read(toastProvider.notifier)
                  .show(echo.isSaved ? 'Removed from saved' : 'Saved');
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.flag_outlined,
              color: context.buodoColors.textMuted,
            ),
            title: const Text('Report', style: AppTypography.itemTitle),
            onTap: () {
              Navigator.pop(context);
              ref
                  .read(toastProvider.notifier)
                  .show('Reported. Thanks for helping keep this space safe.');
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.block_rounded,
              color: AppColors.destructive,
            ),
            title: Text(
              'Block this person',
              style: AppTypography.itemTitle.copyWith(color: AppColors.destructive),
            ),
            onTap: () {
              Navigator.pop(context);
              ref.read(echoesControllerProvider.notifier).blockEcho(echo.id);
              ref.read(toastProvider.notifier).show('Blocked');
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.buodoColors;
    final echoesState = ref.watch(echoesControllerProvider);
    final playerState = ref.watch(audioPlayerControllerProvider);
    final isPlaying = playerState.isPlaying(echo.id);
    final progress = playerState.getProgress(echo.id);

    final bool matchesMood = echoesState.todayCheckIn != null &&
        echoesState.todayCheckIn!.mood == echo.mood;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.borderLine, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: colors.surfaceCardSecondary,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.borderLine, width: 1.0),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      echo.isAnon ? '?' : echo.name.substring(0, 1),
                      style: AppTypography.pillSmallText.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        echo.name,
                        style: AppTypography.pillSmallText.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        '${echo.timeAgo} ago${matchesMood ? ' · matches how you feel' : ''}',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.more_horiz_rounded),
                color: colors.textMuted,
                onPressed: () => _showMoreMenu(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Echo Title
          Text(echo.title, style: AppTypography.itemTitle),
          const SizedBox(height: 6),

          // Mood Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colors.surfaceCardSecondary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: echo.mood.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(echo.mood.label, style: AppTypography.tagText),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Waveform Player Row
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  ref
                      .read(audioPlayerControllerProvider.notifier)
                      .play(echo.id, echo.durationSeconds, audioPath: echo.audioPath);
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
                  echoId: echo.id,
                  durationSeconds: echo.durationSeconds,
                  customBars: echo.waveformBars,
                  audioPath: echo.audioPath,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 40,
                child: Text(
                  isPlaying || progress > 0
                      ? DateFormatter.formatDuration(
                          (progress * echo.durationSeconds).round())
                      : DateFormatter.formatDuration(echo.durationSeconds),
                  textAlign: TextAlign.right,
                  style: AppTypography.caption,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Action Buttons: Relatable & Save
          Row(
            children: [
              InkWell(
                onTap: () {
                  ref
                      .read(echoesControllerProvider.notifier)
                      .toggleReaction(echo.id);
                },
                borderRadius: BorderRadius.circular(999),
                child: Ink(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: echo.isReacted ? colors.accent : colors.surfaceCardSecondary,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: echo.isReacted ? colors.accent : colors.borderLine,
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        echo.isReacted
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 18,
                        color: echo.isReacted
                            ? AppColors.textDark
                            : colors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Relatable · ${echo.relatableCount}',
                        style: AppTypography.bodySmall.copyWith(
                          color: echo.isReacted
                              ? AppColors.textDark
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  ref
                      .read(echoesControllerProvider.notifier)
                      .toggleSave(echo.id);
                },
                borderRadius: BorderRadius.circular(999),
                child: Ink(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: echo.isSaved ? colors.accent : colors.surfaceCardSecondary,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: echo.isSaved ? colors.accent : colors.borderLine,
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        echo.isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 18,
                        color:
                            echo.isSaved ? AppColors.textDark : colors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        echo.isSaved ? 'Saved' : 'Save',
                        style: AppTypography.bodySmall.copyWith(
                          color: echo.isSaved
                              ? AppColors.textDark
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
