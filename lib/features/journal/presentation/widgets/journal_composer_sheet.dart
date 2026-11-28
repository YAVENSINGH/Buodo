import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast_overlay.dart';
import '../../../echoes/domain/entities/mood.dart';
import '../../domain/entities/journal_entry.dart';
import '../controllers/journal_controller.dart';

class JournalComposerSheet extends ConsumerStatefulWidget {
  const JournalComposerSheet({super.key, this.entry});

  final JournalEntry? entry;

  @override
  ConsumerState<JournalComposerSheet> createState() =>
      _JournalComposerSheetState();
}

class _JournalComposerSheetState extends ConsumerState<JournalComposerSheet> {
  late final TextEditingController _textController;
  Mood? _selectedMood;

  static const List<String> _prompts = [
    'What affected your mood today?',
    'What was one good moment today?',
    'What felt difficult?',
    'What helped you feel better?',
    'What would you like to let go of today?',
  ];

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.entry?.text ?? '');
    _selectedMood = widget.entry?.mood;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _appendPrompt(String prompt) {
    final current = _textController.text;
    final separator = current.isNotEmpty ? '\n' : '';
    _textController.text = '$current$separator$prompt\n';
    _textController.selection = TextSelection.fromPosition(
      TextPosition(offset: _textController.text.length),
    );
  }

  void _save() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ref.read(toastProvider.notifier).show('Write something first');
      return;
    }

    ref.read(journalControllerProvider.notifier).saveEntry(
          id: widget.entry?.id,
          mood: _selectedMood,
          text: text,
        );

    Navigator.pop(context);
    ref.read(toastProvider.notifier).show('Entry saved');
  }

  void _delete() {
    if (widget.entry == null) return;
    ref
        .read(journalControllerProvider.notifier)
        .deleteEntry(widget.entry!.id);
    Navigator.pop(context);
    ref.read(toastProvider.notifier).show('Entry deleted');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;
    final isEditing = widget.entry != null;

    final dateLabel = isEditing
        ? '${DateFormatter.formatDate(widget.entry!.date)} · ${DateFormatter.formatTime(widget.entry!.date)}'
        : 'Date and time are added automatically · Private';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(isEditing ? 'Edit entry' : 'New entry',
            style: AppTypography.sheetTitle),
        const SizedBox(height: 4),
        Text(dateLabel,
            style: AppTypography.label.copyWith(color: colors.textMuted)),
        const SizedBox(height: 14),

        // Prompts carousel
        const Text('Prompts (optional)', style: AppTypography.label),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _prompts.map((p) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: AppChip(
                  label: p,
                  isSelected: false,
                  onTap: () => _appendPrompt(p),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),

        // Text input
        AppTextField(
          controller: _textController,
          hintText: 'Write in your own way…',
          maxLines: 7,
        ),
        const SizedBox(height: 16),

        // Mood label selector
        const Text('Mood label (optional)', style: AppTypography.label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: Mood.values.map((mood) {
            final isSelected = _selectedMood == mood;
            return AppChip(
              label: mood.label,
              isSelected: isSelected,
              dotColor: mood.color,
              customActiveColor: mood.color,
              onTap: () {
                setState(() {
                  _selectedMood = isSelected ? null : mood;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 20),

        // Save entry button
        AppPillButton(
          label: 'Save entry',
          isFullWidth: true,
          customBackgroundColor: AppColors.accentJournal,
          customTextColor: AppColors.textJournalDark,
          onPressed: _save,
        ),

        if (isEditing) ...[
          const SizedBox(height: 10),
          AppPillButton(
            label: 'Delete entry',
            variant: AppPillButtonVariant.ghost,
            isFullWidth: true,
            customTextColor: AppColors.destructive,
            onPressed: _delete,
          ),
        ],
      ],
    );
  }
}
