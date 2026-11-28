import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_modal_sheet.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast_overlay.dart';
import '../../../care/presentation/widgets/calm_sheet.dart';
import '../../../care/presentation/widgets/nurish_sheet.dart';
import '../../../echoes/presentation/widgets/create_echo_sheet.dart';
import '../../../journal/presentation/widgets/journal_composer_sheet.dart';
import '../../../navigation/domain/entities/app_tab.dart';
import '../../../navigation/presentation/controllers/navigation_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../data/services/assistant_action_engine.dart';
import '../../domain/entities/chat_message.dart';
import '../controllers/discover_controller.dart';
import 'booking_consultation_sheet.dart';

class AssistantCard extends ConsumerStatefulWidget {
  const AssistantCard({super.key, this.onScrollToPros});

  final VoidCallback? onScrollToPros;

  @override
  ConsumerState<AssistantCard> createState() => _AssistantCardState();
}

class _AssistantCardState extends ConsumerState<AssistantCard> {
  late final TextEditingController _inputController;
  final ScrollController _scrollController = ScrollController();

  static const List<String> _quickPrompts = [
    'Book Dr. Aarav',
    'Help with sleep',
    'Start CALM breathing',
    'Open my journal',
  ];

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendQuery([String? query]) {
    final text = query ?? _inputController.text;
    if (text.trim().isEmpty) return;
    _inputController.clear();
    ref.read(assistantControllerProvider.notifier).sendMessage(text);
  }

  void _bookSlot(int professionalId, String slot) {
    final result = ref
        .read(assistantControllerProvider.notifier)
        .bookFromAssistant(professionalId: professionalId, timeSlot: slot);

    if (result == BookingResult.booked) {
      ref.read(toastProvider.notifier).show('Booked for $slot');
      ref.read(navigationControllerProvider.notifier).setTab(AppTab.care);
    } else if (result == BookingResult.alreadyBooked) {
      ref.read(toastProvider.notifier).show('This slot is already booked');
    } else {
      ref.read(toastProvider.notifier).show('Professional not found');
    }
  }

  void _handleAction(ChatMessage msg) {
    final target = msg.actionTarget;
    if (target == null) return;

    switch (target) {
      case 'booking':
        final proId = msg.professionalId;
        if (proId == null) {
          widget.onScrollToPros?.call();
          return;
        }
        if (msg.suggestedSlot != null) {
          _bookSlot(proId, msg.suggestedSlot!);
          return;
        }
        final pro = AssistantActionEngine.findProfessionalById(
          ref.read(discoverControllerProvider).professionals,
          proId,
        );
        if (pro != null) {
          showAppModalSheet(
            context: context,
            child: BookingConsultationSheet(
              professional: pro,
              initialSlot: msg.suggestedSlot,
            ),
          );
        } else {
          widget.onScrollToPros?.call();
        }
        break;
      case 'pros':
        if (msg.specialtyFilter != null) {
          ref
              .read(discoverControllerProvider.notifier)
              .setFilter(msg.specialtyFilter!);
        }
        widget.onScrollToPros?.call();
        break;
      case 'care':
        ref.read(navigationControllerProvider.notifier).setTab(AppTab.care);
        break;
      case 'profile':
        ref.read(profileControllerProvider.notifier).open();
        break;
      case 'journal':
        ref.read(navigationControllerProvider.notifier).setTab(AppTab.journal);
        break;
      case 'new_journal':
        ref.read(navigationControllerProvider.notifier).setTab(AppTab.journal);
        showAppModalSheet(
          context: context,
          child: const JournalComposerSheet(),
        );
        break;
      case 'calm':
        ref.read(navigationControllerProvider.notifier).setTab(AppTab.care);
        showAppModalSheet(context: context, child: const CalmSheet());
        break;
      case 'nurish':
        ref.read(navigationControllerProvider.notifier).setTab(AppTab.care);
        showAppModalSheet(context: context, child: const NurishSheet());
        break;
      case 'echoes':
        ref.read(navigationControllerProvider.notifier).setTab(AppTab.echoes);
        break;
      case 'create_echo':
        ref.read(navigationControllerProvider.notifier).setTab(AppTab.echoes);
        showAppModalSheet(context: context, child: const CreateEchoSheet());
        break;
      case 'insights':
        ref.read(navigationControllerProvider.notifier).setTab(AppTab.insights);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;
    final messages = ref.watch(assistantControllerProvider);
    final isSending = messages.any((m) => m.isLoading);

    ref.listen<int>(
      assistantControllerProvider.select((list) => list.length),
      (previous, next) {
        if (previous != next) {
          _scrollToBottom();
        }
      },
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF101C2C), Color(0xFF141518)],
          stops: [0.0, 0.8],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.borderLine, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.accentDiscover,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'BUØDO Assistant',
                    style: AppTypography.cardHeading,
                  ),
                ],
              ),
              if (messages.length > 1)
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  color: colors.textMuted,
                  tooltip: 'Reset chat',
                  onPressed: isSending
                      ? null
                      : () => ref
                          .read(assistantControllerProvider.notifier)
                          .clearMessages(),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Message bubbles list
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: ListView.builder(
              controller: _scrollController,
              shrinkWrap: true,
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                if (msg.isUser) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      constraints: const BoxConstraints(maxWidth: 280),
                      decoration: BoxDecoration(
                        color: AppColors.accentDiscover,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        msg.text,
                        style: AppTypography.bodySecondary.copyWith(
                          color: AppColors.textOnAccentDark,
                        ),
                      ),
                    ),
                  );
                }

                if (msg.isLoading) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceCardSecondary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const _TypingIndicator(),
                    ),
                  );
                }

                final slots = msg.availableSlots;
                final showInlineSlots = msg.actionTarget == 'booking' &&
                    msg.professionalId != null &&
                    slots != null &&
                    slots.isNotEmpty;

                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    constraints: const BoxConstraints(maxWidth: 310),
                    decoration: BoxDecoration(
                      color: colors.surfaceCardSecondary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.text,
                          style: AppTypography.bodySecondary.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        if (showInlineSlots) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: slots.map((slot) {
                              return AppChip(
                                label: slot,
                                isSelected: msg.suggestedSlot == slot,
                                customActiveColor: AppColors.accentDiscover,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                onTap: () =>
                                    _bookSlot(msg.professionalId!, slot),
                              );
                            }).toList(),
                          ),
                        ],
                        if (msg.actionTarget != null &&
                            msg.actionLabel != null) ...[
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () => _handleAction(msg),
                            borderRadius: BorderRadius.circular(999),
                            child: Ink(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentDiscover,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (msg.actionTarget == 'booking') ...[
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      size: 14,
                                      color: AppColors.textOnAccentDark,
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Flexible(
                                    child: Text(
                                      msg.actionLabel!,
                                      style: AppTypography.tagText.copyWith(
                                        color: AppColors.textOnAccentDark,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Quick Prompts Carousel
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _quickPrompts.map((prompt) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: AppChip(
                    label: prompt,
                    isSelected: false,
                    onTap: isSending ? null : () => _sendQuery(prompt),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Input Row
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _inputController,
                  hintText: 'Ask to book or navigate…',
                  borderRadius: 999,
                  onSubmitted: (_) => isSending ? null : _sendQuery(),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: isSending ? null : () => _sendQuery(),
                child: Opacity(
                  opacity: isSending ? 0.5 : 1.0,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppColors.accentDiscover,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: AppColors.textOnAccentDark,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Assistant helps with appointment booking, navigation and general questions. It does not diagnose or provide therapy.',
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final phase = (_controller.value * 3 - index).clamp(0.0, 1.0);
            final opacity = 0.35 + (0.65 * (1.0 - (phase - 0.5).abs() * 2).clamp(0.0, 1.0));
            return Container(
              width: 7,
              height: 7,
              margin: EdgeInsets.only(right: index < 2 ? 5 : 0),
              decoration: BoxDecoration(
                color: AppColors.accentDiscover.withValues(alpha: opacity),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
