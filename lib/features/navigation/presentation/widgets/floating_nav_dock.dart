import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../domain/entities/app_tab.dart';
import '../controllers/navigation_controller.dart';

class FloatingNavDock extends ConsumerWidget {
  const FloatingNavDock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.buodoColors;
    final currentTab = ref.watch(navigationControllerProvider);
    final nav = ref.read(navigationControllerProvider.notifier);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        height: 120,
        padding: const EdgeInsets.only(bottom: 20, left: 14, right: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              colors.bgPrimary.withValues(alpha: 0.85),
              colors.bgPrimary,
            ],
            stops: const [0.0, 0.4, 1.0],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: AppTab.values.map((tab) {
            final isSelected = currentTab == tab;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5.0),
              child: GestureDetector(
                onTap: () => nav.setTab(tab),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  width: isSelected ? 86 : 54,
                  height: isSelected ? 86 : 54,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.activeNavBackground
                        : colors.buttonDefault,
                    shape: BoxShape.circle,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: tab.accentColor.withValues(alpha: 0.25),
                              blurRadius: 14,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    tab.icon,
                    size: isSelected ? 34 : 24,
                    color: isSelected ? tab.accentColor : colors.textMuted,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
