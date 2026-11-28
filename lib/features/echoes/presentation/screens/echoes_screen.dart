import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_modal_sheet.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../../core/widgets/app_toast_overlay.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/entities/mood.dart';
import '../controllers/echoes_controller.dart';
import '../widgets/create_echo_sheet.dart';
import '../widgets/daily_checkin_card.dart';
import '../widgets/echo_card.dart';

class EchoesScreen extends ConsumerWidget {
  const EchoesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.buodoColors;
    final state = ref.watch(echoesControllerProvider);
    final controller = ref.read(echoesControllerProvider.notifier);

    final tags = ['All', ...Mood.values.map((m) => m.label)];

    // Filter and sort:
    final filtered = state.echoes
        .where((e) => !e.isBlocked || e.isMine)
        .where((e) => state.filter == 'All' || e.mood.label == state.filter)
        .toList();

    filtered.sort((a, b) {
      final userMood = state.todayCheckIn?.mood;
      final aMatches = userMood != null && a.mood == userMood;
      final bMatches = userMood != null && b.mood == userMood;
      if (aMatches && !bMatches) return -1;
      if (!aMatches && bMatches) return 1;
      return 0;
    });

    return CustomScrollView(
      slivers: [
        // Top padding + Header + Check-In + Create Button + Filter
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Screen Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Echoes', style: AppTypography.screenTitle),
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.borderLine, width: 1.5),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.notifications_none_rounded),
                          color: colors.textMuted,
                          onPressed: () {
                            ref
                                .read(toastProvider.notifier)
                                .show('No new notifications');
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          ref.read(profileControllerProvider.notifier).open();
                        },
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: AppColors.avatarBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3.0),
                          ),
                          alignment: Alignment.center,
                          child: const Text('Ø', style: AppTypography.avatarMonogram),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Daily Check-In Card
              const DailyCheckInCard(),

              // Create Echo Button
              AppPillButton(
                label: 'Create Echo',
                icon: const Icon(Icons.mic_rounded, color: AppColors.textDark),
                isFullWidth: true,
                onPressed: () {
                  showAppModalSheet(
                    context: context,
                    child: const CreateEchoSheet(),
                  );
                },
              ),
              const SizedBox(height: 18),

              // Mood filter scrollable bar
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: tags.map((tag) {
                    final isSelected = state.filter == tag;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: AppChip(
                        label: tag,
                        isSelected: isSelected,
                        onTap: () => controller.setFilter(tag),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
            ]),
          ),
        ),

        // Echo Feed — LAZY! Sirf visible cards build honge
        if (filtered.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final echo = filtered[index];
                return RepaintBoundary(
                  child: EchoCard(key: ValueKey(echo.id), echo: echo),
                );
              },
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 40),
                alignment: Alignment.center,
                child: const Text(
                  'No Echoes here yet. Be the first to share one.',
                  style: AppTypography.bodyMuted,
                ),
              ),
            ),
          ),

        // Footer
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 150),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: Text(
                'Sample Echoes. Audio playback is simulated in this prototype.',
                textAlign: TextAlign.center,
                style: AppTypography.caption,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
