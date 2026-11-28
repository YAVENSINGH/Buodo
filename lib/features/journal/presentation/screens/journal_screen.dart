import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_modal_sheet.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../echoes/presentation/controllers/echoes_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../controllers/journal_controller.dart';
import '../widgets/journal_composer_sheet.dart';
import '../widgets/journal_entry_card.dart';

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final journalState = ref.watch(journalControllerProvider);
    final echoesState = ref.watch(echoesControllerProvider);
    final controller = ref.read(journalControllerProvider.notifier);

    final q = journalState.searchQuery.toLowerCase();
    final filtered = journalState.entries.where((j) {
      if (q.isEmpty) return true;
      final textMatch = j.text.toLowerCase().contains(q);
      final moodMatch = (j.mood?.label ?? '').toLowerCase().contains(q);
      return textMatch || moodMatch;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Journal', style: AppTypography.screenTitle),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          showAppModalSheet(
                            context: context,
                            child: const JournalComposerSheet(),
                          );
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: AppColors.accentJournal,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: AppColors.textJournalDark,
                            size: 26,
                          ),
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

              // Privacy & Overview Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF241C15), Color(0xFF141518)],
                    stops: [0.0, 0.75],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFF25272C), width: 1.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.lock_rounded,
                          size: 16,
                          color: AppColors.terra,
                        ),
                        const SizedBox(width: 8),
                        const Text('Private. Only you can see this.',
                            style: AppTypography.label),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${journalState.entries.length} entries',
                      style: AppTypography.cardTitleBig,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      echoesState.todayCheckIn != null
                          ? 'Latest check-in: ${echoesState.todayCheckIn!.mood.label}'
                          : 'No check-in yet',
                      style: AppTypography.bodyMuted,
                    ),
                    const SizedBox(height: 16),
                    AppPillButton(
                      label: 'Write an entry',
                      icon: const Icon(Icons.edit_outlined,
                          size: 20, color: AppColors.textJournalDark),
                      isFullWidth: true,
                      customBackgroundColor: AppColors.accentJournal,
                      customTextColor: AppColors.textJournalDark,
                      onPressed: () {
                        showAppModalSheet(
                          context: context,
                          child: const JournalComposerSheet(),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Search input bar
              AppTextField(
                controller: _searchController,
                hintText: 'Search entries',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
                onChanged: (val) => controller.setSearchQuery(val),
              ),
              const SizedBox(height: 14),
            ]),
          ),
        ),

        // Lazy Journal Entries
        if (filtered.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 150),
            sliver: SliverList.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final entry = filtered[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14.0),
                  child: RepaintBoundary(
                    child: JournalEntryCard(entry: entry),
                  ),
                );
              },
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 150),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 40),
                alignment: Alignment.center,
                child: Text(
                  journalState.entries.isNotEmpty
                      ? 'No entries match your search.'
                      : 'Nothing here yet. Write your first entry.',
                  style: AppTypography.bodyMuted,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
