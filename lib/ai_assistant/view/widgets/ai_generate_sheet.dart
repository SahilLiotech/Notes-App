import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notes_app/ai_assistant/controller/ai_generator_controller.dart';
import 'package:notes_app/ai_assistant/model/ai_models.dart';
import 'package:notes_app/core/config/app_constants.dart';
import 'package:notes_app/core/utils/custom_toast.dart';
import 'package:notes_app/core/utils/note_content_parser.dart';
import 'package:notes_app/notes/controller/notes_controller.dart';
import 'package:notes_app/notes/model/note_model.dart';

class AiGenerateSheet extends ConsumerStatefulWidget {
  const AiGenerateSheet({super.key});

  static Future<NoteModel?> show(BuildContext context) {
    return showModalBottomSheet<NoteModel?>(context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => const AiGenerateSheet());
  }

  @override
  ConsumerState<AiGenerateSheet> createState() => _AiGenerateSheetState();
}

class _AiGenerateSheetState extends ConsumerState<AiGenerateSheet> {
  final TextEditingController _promptController = TextEditingController();
  final ValueNotifier<AiNoteFormat> _format = ValueNotifier<AiNoteFormat>(AiNoteFormat.structured);

  @override
  void dispose() {
    _promptController.dispose();
    _format.dispose();
    super.dispose();
  }

  void _generate() {
    FocusScope.of(context).unfocus();
    ref.read(aiGeneratorControllerProvider.notifier).generate(prompt: _promptController.text, format: _format.value);
  }

  Future<void> _saveDraft(AiNoteDraft draft) async {
    final now = DateTime.now();
    final note = NoteModel(
      title: draft.title,
      content: NoteContentParser.markdownToDeltaJson(draft.markdownContent),
      createdAt: now,
      updatedAt: now,
      category: AppConstants.categoryAiGenerated,
    );
    final created = await ref.read(notesControllerProvider.notifier).createNote(note);
    if (!mounted) return;
    if (created != null) {
      CustomToast.showSuccess('Saved', 'Note added to your library.');
      Navigator.of(context).pop(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final aiState = ref.watch(aiGeneratorControllerProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 640, maxHeight: MediaQuery.sizeOf(context).height * 0.88),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Generate Note', style: theme.textTheme.titleLarge)),
                  IconButton(onPressed: () => Navigator.of(context).pop(), tooltip: 'Close', icon: const Icon(Icons.close_rounded)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _promptController,
                maxLines: 3,
                minLines: 2,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _generate(),
                decoration: const InputDecoration(hintText: 'Topic or prompt (e.g., Q2 roadmap meeting agenda)'),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<AiNoteFormat>(
                valueListenable: _format,
                builder:
                    (context, selected, _) => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          AiNoteFormat.values.map((format) {
                            final isSelected = format == selected;
                            return ChoiceChip(
                              label: Text(format.label),
                              selected: isSelected,
                              showCheckmark: false,
                              labelStyle: theme.textTheme.labelMedium?.copyWith(
                                color: isSelected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              ),
                              onSelected: (_) => _format.value = format,
                            );
                          }).toList(),
                    ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: aiState.isLoading ? null : _generate,
                  child: Text(aiState.isLoading ? 'Generating...' : 'Generate Draft'),
                ),
              ),
              if (aiState.hasError) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppConstants.radiusInput),
                    border: Border.all(color: colorScheme.error),
                  ),
                  child: Text(aiState.error.toString(), style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.error)),
                ),
              ],
              if (aiState.value != null) ...[
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppConstants.radiusCard),
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: RepaintBoundary(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(aiState.value!.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 10),
                        Divider(color: colorScheme.outlineVariant),
                        const SizedBox(height: 10),
                        MarkdownBody(data: aiState.value!.markdownContent, selectable: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: aiState.isLoading ? null : _generate, child: const Text('Regenerate'))),
                    const SizedBox(width: 12),
                    Expanded(child: FilledButton(onPressed: () => _saveDraft(aiState.value!), child: const Text('Save as Note'))),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
