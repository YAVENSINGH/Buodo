import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_toast_overlay.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';

class ProfileOverlay extends ConsumerWidget {
  const ProfileOverlay({super.key});

  static const List<(IconData, String)> _menuItems = [
    (Icons.help_outline_rounded, 'Help & support'),
    (Icons.person_outline_rounded, 'Profile details'),
    (Icons.tune_rounded, 'App settings'),
    (Icons.lock_reset_rounded, 'Delete mood history'),
    (Icons.close_rounded, 'Delete account data'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.buodoColors;
    final isOpen = ref.watch(profileControllerProvider);
    final authState = ref.watch(authControllerProvider);

    if (!isOpen) return const SizedBox.shrink();

    return Material(
      color: colors.bgPrimary,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 30),
                    color: colors.textPrimary,
                    onPressed: () {
                      ref.read(profileControllerProvider.notifier).close();
                    },
                  ),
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
                ],
              ),
              const SizedBox(height: 22),

              // Profile Card
              Container(
                padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
                decoration: BoxDecoration(
                  color: colors.surfaceCard,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: colors.borderLine, width: 1.0),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: const BoxDecoration(
                        color: AppColors.splashBg,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text('Ø',
                          style: AppTypography.profileAvatarMonogram),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      authState.userName.toUpperCase(),
                      style: AppTypography.sheetTitle.copyWith(letterSpacing: 1.0),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      authState.userEmail.isNotEmpty
                          ? authState.userEmail
                          : 'Journal is private by default',
                      style: AppTypography.bodyMuted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Privacy & Export data cards
              Row(
                children: [
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          ref
                              .read(toastProvider.notifier)
                              .show('Privacy controls need a connected account service');
                        },
                        borderRadius: BorderRadius.circular(28),
                        child: Ink(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colors.surfaceCard,
                            borderRadius: BorderRadius.circular(28),
                            border:
                                Border.all(color: colors.borderLine, width: 1.0),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF3A3320),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.lock_outline_rounded,
                                  color: AppColors.moodHappy,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(height: 26),
                              Text('Privacy', style: AppTypography.itemTitle),
                              const SizedBox(height: 2),
                              Text('Journal and mood',
                                  style: AppTypography.bodyMuted),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          ref
                              .read(toastProvider.notifier)
                              .show('Export needs a connected data service');
                        },
                        borderRadius: BorderRadius.circular(28),
                        child: Ink(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colors.surfaceCard,
                            borderRadius: BorderRadius.circular(28),
                            border:
                                Border.all(color: colors.borderLine, width: 1.0),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF1D2C24),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.file_download_outlined,
                                  color: AppColors.green,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(height: 26),
                              Text('Export data', style: AppTypography.itemTitle),
                              const SizedBox(height: 2),
                              Text('Where supported',
                                  style: AppTypography.bodyMuted),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // Account & Settings
              const Text('ACCOUNT & SETTINGS', style: AppTypography.label),
              const SizedBox(height: 10),
              ..._menuItems.map((item) {
                return InkWell(
                  onTap: () {
                    ref
                        .read(toastProvider.notifier)
                        .show('${item.$2}: needs a connected service');
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                    child: Row(
                      children: [
                        Icon(item.$1, color: colors.textMuted, size: 24),
                        const SizedBox(width: 20),
                        Text(item.$2, style: AppTypography.itemTitle),
                      ],
                    ),
                  ),
                );
              }),
              InkWell(
                onTap: () async {
                  ref.read(profileControllerProvider.notifier).close();
                  await ref.read(authControllerProvider.notifier).logout();
                  ref.read(toastProvider.notifier).show('Logged out');
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.logout_rounded,
                        color: AppColors.destructive,
                        size: 24,
                      ),
                      const SizedBox(width: 20),
                      Text(
                        'Log out',
                        style: AppTypography.itemTitle.copyWith(
                          color: AppColors.destructive,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
