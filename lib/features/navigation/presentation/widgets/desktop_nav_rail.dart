import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/entities/app_tab.dart';
import '../controllers/navigation_controller.dart';

class DesktopNavRail extends ConsumerWidget {
  const DesktopNavRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.buodoColors;
    final currentTab = ref.watch(navigationControllerProvider);
    final nav = ref.read(navigationControllerProvider.notifier);

    return Container(
      width: 96,
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        border: Border(right: BorderSide(color: colors.borderLine, width: 1.0)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text(
              'BUØDO',
              style: AppTypography.itemTitle.copyWith(
                color: AppColors.splashBrandText,
                letterSpacing: 2,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: AppTab.values.map((tab) {
                  final isSelected = currentTab == tab;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: IconButton(
                      iconSize: isSelected ? 32 : 24,
                      icon: Icon(
                        tab.icon,
                        color: isSelected ? tab.accentColor : colors.textMuted,
                      ),
                      tooltip: tab.label,
                      onPressed: () => nav.setTab(tab),
                    ),
                  );
                }).toList(),
              ),
            ),
            GestureDetector(
              onTap: () {
                ref.read(profileControllerProvider.notifier).open();
              },
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.avatarBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.0),
                ),
                alignment: Alignment.center,
                child: const Text('Ø', style: AppTypography.avatarMonogram),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
