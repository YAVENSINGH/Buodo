import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../controllers/discover_controller.dart';
import '../widgets/assistant_card.dart';
import '../widgets/professional_card.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _prosKey = GlobalKey();

  static const List<String> _specializations = [
    'All',
    'Anxiety',
    'Stress',
    'Sleep',
    'Relationships',
    'Grief',
    'Burnout',
    'Mood',
  ];

  void _scrollToPros() {
    final context = _prosKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(discoverControllerProvider);
    final controller = ref.read(discoverControllerProvider.notifier);

    final filtered = state.professionals.where((p) {
      if (state.filter == 'All') return true;
      return p.specializations.contains(state.filter);
    }).toList();

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Discover', style: AppTypography.screenTitle),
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
              const SizedBox(height: 18),

              // Assistant Card
              AssistantCard(onScrollToPros: _scrollToPros),
              const SizedBox(height: 24),

              // Professionals Title Anchor
              Container(
                key: _prosKey,
                child: const Text('Professionals', style: AppTypography.sectionHeader),
              ),
              const SizedBox(height: 12),

              // Specialization Filters
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _specializations.map((spec) {
                    final isSelected = state.filter == spec;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: AppChip(
                        label: spec,
                        isSelected: isSelected,
                        onTap: () => controller.setFilter(spec),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
            ]),
          ),
        ),

        // Lazy Professionals List
        if (filtered.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final pro = filtered[index];
                return RepaintBoundary(
                  child: ProfessionalCard(
                    key: ValueKey(pro.id),
                    professional: pro,
                  ),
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
                  'No professionals match this filter.',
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
                'Sample profiles for the prototype.',
                style: AppTypography.caption,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
