import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notes_app/ai_assistant/controller/ai_summarizer_controller.dart';
import 'package:notes_app/ai_assistant/model/ai_models.dart';
import 'package:notes_app/core/config/app_constants.dart';
import 'package:notes_app/core/utils/custom_toast.dart';
import 'package:notes_app/notes/controller/notes_controller.dart';
import 'package:notes_app/notes/model/note_model.dart';

class AiSummarizeSheet extends ConsumerStatefulWidget {
  final NoteModel? initialNote;
  final String? initialTitle;
  final String? initialContent;

  const AiSummarizeSheet({super.key, this.initialNote, this.initialTitle, this.initialContent});

  static Future<String?> show(BuildContext context, {NoteModel? initialNote, String? initialTitle, String? initialContent}) {
    return showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AiSummarizeSheet(initialNote: initialNote, initialTitle: initialTitle, initialContent: initialContent),
    );
  }

  @override
  ConsumerState<AiSummarizeSheet> createState() => _AiSummarizeSheetState();
}

class _AiSummarizeSheetState extends ConsumerState<AiSummarizeSheet> {
  final ValueNotifier<NoteModel?> _selectedNote = ValueNotifier<NoteModel?>(null);
  final ValueNotifier<AiSummaryLength> _length = ValueNotifier<AiSummaryLength>(AiSummaryLength.brief);

  bool get _hasInlineContent => widget.initialContent != null && widget.initialContent!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _selectedNote.value = widget.initialNote;
    if (_hasInlineContent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _summarize();
      });
    }
  }

  @override
  void dispose() {
    _selectedNote.dispose();
    _length.dispose();
    super.dispose();
  }

  void _summarize() {
    final title = _hasInlineContent ? (widget.initialTitle ?? 'Untitled Note') : (_selectedNote.value?.displayTitle ?? '');
    final content = _hasInlineContent ? widget.initialContent! : (_selectedNote.value?.plainText ?? '');

    if (content.trim().isEmpty) {
      CustomToast.showInfo('Select a note', 'Choose a note with text content to summarize.');
      return;
    }

    ref.read(aiSummarizerControllerProvider.notifier).summarize(title: title, plainText: content, length: _length.value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final summaryState = ref.watch(aiSummarizerControllerProvider);
    final notes = ref.watch(notesControllerProvider).value ?? const <NoteModel>[];

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 640, maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Summarize Note', style: theme.textTheme.titleLarge)),
                IconButton(onPressed: () => Navigator.of(context).pop(), tooltip: 'Close', icon: const Icon(Icons.close_rounded)),
              ],
            ),
            if (!_hasInlineContent) ...[
              const SizedBox(height: 12),
              ValueListenableBuilder<NoteModel?>(
                valueListenable: _selectedNote,
                builder:
                    (context, selected, _) => DropdownButtonFormField<NoteModel>(
                      initialValue: notes.contains(selected) ? selected : null,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Choose a note'),
                      items:
                          notes.map((note) {
                            return DropdownMenuItem<NoteModel>(
                              value: note,
                              child: Text(note.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                      onChanged: (value) {
                        _selectedNote.value = value;
                      },
                    ),
              ),
            ],
            const SizedBox(height: 12),
            ValueListenableBuilder<AiSummaryLength>(
              valueListenable: _length,
              builder:
                  (context, current, _) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        AiSummaryLength.values.map((len) {
                          final isSelected = len == current;
                          return ChoiceChip(
                            label: Text(len.label),
                            selected: isSelected,
                            showCheckmark: false,
                            labelStyle: theme.textTheme.labelMedium?.copyWith(
                              color: isSelected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            ),
                            onSelected: (_) => _length.value = len,
                          );
                        }).toList(),
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: summaryState.isLoading ? null : _summarize,
                child: Text(summaryState.isLoading ? 'Summarizing...' : 'Generate Summary'),
              ),
            ),
            if (summaryState.hasError) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppConstants.radiusInput),
                  border: Border.all(color: colorScheme.error),
                ),
                child: Text(summaryState.error.toString(), style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.error)),
              ),
            ],
            if (summaryState.value != null) ...[
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppConstants.radiusCard),
                  border: Border.all(color: colorScheme.outline),
                ),
                child: RepaintBoundary(child: MarkdownBody(data: summaryState.value!, selectable: true)),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: summaryState.value!));
                        CustomToast.showSuccess('Copied', 'Summary copied to clipboard.');
                      },
                      child: const Text('Copy'),
                    ),
                  ),
                  if (_hasInlineContent) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(onPressed: () => Navigator.of(context).pop(summaryState.value), child: const Text('Insert in Note')),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
