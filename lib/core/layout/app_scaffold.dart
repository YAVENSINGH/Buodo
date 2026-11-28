import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/care/presentation/screens/care_screen.dart';
import '../../features/discover/presentation/screens/discover_screen.dart';
import '../../features/echoes/presentation/screens/echoes_screen.dart';
import '../../features/insights/presentation/screens/insights_screen.dart';
import '../../features/journal/presentation/screens/journal_screen.dart';
import '../../features/navigation/domain/entities/app_tab.dart';
import '../../features/navigation/presentation/controllers/navigation_controller.dart';
import '../../features/navigation/presentation/widgets/desktop_nav_rail.dart';
import '../../features/navigation/presentation/widgets/floating_nav_dock.dart';
import '../../features/profile/presentation/widgets/profile_overlay.dart';
import '../theme/app_theme_extension.dart';
import '../widgets/app_toast_overlay.dart';
import 'responsive_breakpoints.dart';

class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.buodoColors;
    final currentTab = ref.watch(navigationControllerProvider);
    final isDesktop = context.isDesktop;

    // IndexedStack: saari screens memory me rehti hain,
    // sirf selected wali visible hoti hai. Tab switch = INSTANT, no rebuild!
    final int currentIndex = AppTab.values.indexOf(currentTab);

    final Widget appBody = Stack(
      children: [
        // Screen Content — IndexedStack se lag-free tab switching
        Positioned.fill(
          child: IndexedStack(
            index: currentIndex,
            children: const [
              EchoesScreen(),
              DiscoverScreen(),
              JournalScreen(),
              CareScreen(),
              InsightsScreen(),
            ],
          ),
        ),

        // Floating Bottom Navigation (Only on mobile/tablet)
        if (!isDesktop) const FloatingNavDock(),

        // Profile Full-Screen Overlay
        const Positioned.fill(
          child: ProfileOverlay(),
        ),

        // Toast Overlay
        const AppToastOverlay(),
      ],
    );

    // If on a wide screen, provide clean framing and desktop rail
    if (isDesktop) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Row(
          children: [
            const DesktopNavRail(),
            Expanded(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(
                    maxWidth: ResponsiveBreakpoints.tabletContentWidth,
                  ),
                  decoration: BoxDecoration(
                    color: colors.bgPrimary,
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black54,
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: appBody,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Mobile / Tablet view: framed to max-width 500 on tablets, full-width on mobile
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: ResponsiveBreakpoints.mobileMaxWidth,
            ),
            color: colors.bgPrimary,
            child: appBody,
          ),
        ),
      ),
    );
  }
}
