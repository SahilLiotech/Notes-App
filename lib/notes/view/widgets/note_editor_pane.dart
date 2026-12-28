import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notes_app/ai_assistant/view/widgets/ai_summarize_sheet.dart';
import 'package:notes_app/core/services/pdf_export_service.dart';
import 'package:notes_app/core/services/share_service.dart';
import 'package:notes_app/core/theme/app_colors.dart';
import 'package:notes_app/core/utils/custom_toast.dart';
import 'package:notes_app/core/utils/date_formatter.dart';
import 'package:notes_app/core/utils/note_content_parser.dart';
import 'package:notes_app/core/widgets/confirm_dialog.dart';
import 'package:notes_app/notes/controller/notes_controller.dart';
import 'package:notes_app/notes/controller/notes_filter_controller.dart';
import 'package:notes_app/notes/model/note_model.dart';
import 'package:notes_app/notes/view/widgets/note_appearance_sheet.dart';
import 'package:notes_app/notes/view/widgets/note_formatting_toolbar.dart';

class NoteEditorPane extends ConsumerStatefulWidget {
  final NoteModel? note;
  final bool showBackButton;
  final VoidCallback? onDeleted;
  final ValueChanged<NoteModel>? onSaved;

  const NoteEditorPane({super.key, this.note, this.showBackButton = false, this.onDeleted, this.onSaved});

  @override
  ConsumerState<NoteEditorPane> createState() => _NoteEditorPaneState();
}

class _NoteEditorPaneState extends ConsumerState<NoteEditorPane> {
  late TextEditingController _titleController;
  late QuillController _quillController;
  final FocusNode _editorFocusNode = FocusNode();
  final ScrollController _editorScrollController = ScrollController();

  final ValueNotifier<bool> _showToolbar = ValueNotifier<bool>(true);
  final ValueNotifier<bool> _hasChanges = ValueNotifier<bool>(false);
  final ValueNotifier<String> _colorKey = ValueNotifier<String>(AppColors.tintDefault);
  final ValueNotifier<String> _category = ValueNotifier<String>('Personal');
  final ValueNotifier<bool> _isPinned = ValueNotifier<bool>(false);

  int? _activeNoteKey;

  @override
  void initState() {
    super.initState();
    _initFromNote(widget.note);
  }

  @override
  void didUpdateWidget(covariant NoteEditorPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.note?.key != widget.note?.key) {
      _disposeControllers();
      _initFromNote(widget.note);
    }
  }

  void _initFromNote(NoteModel? note) {
    _activeNoteKey = note?.key is int ? note!.key as int : null;
    _titleController = TextEditingController(text: note?.title ?? '');
    _quillController = QuillController(
      document: NoteContentParser.toQuillDocument(note?.content ?? ''),
      selection: const TextSelection.collapsed(offset: 0),
    );
    _colorKey.value = note?.colorKey ?? AppColors.tintDefault;
    _category.value = note?.category ?? 'Personal';
    _isPinned.value = note?.isPinned ?? false;
    _hasChanges.value = false;

    _titleController.addListener(_onContentChanged);
    _quillController.document.changes.listen((_) {
      _onContentChanged();
    });
  }

  void _onContentChanged() {
    if (!mounted) return;
    _hasChanges.value = true;
  }

  void _disposeControllers() {
    _titleController.removeListener(_onContentChanged);
    _titleController.dispose();
    _quillController.dispose();
  }

  @override
  void dispose() {
    _disposeControllers();
    _editorFocusNode.dispose();
    _editorScrollController.dispose();
    _showToolbar.dispose();
    _hasChanges.dispose();
    _colorKey.dispose();
    _category.dispose();
    _isPinned.dispose();
    super.dispose();
  }

  Future<bool> _saveNote({bool showFeedback = true}) async {
    final title = _titleController.text.trim();
    final deltaJson = jsonEncode(_quillController.document.toDelta().toJson());
    final plainText = _quillController.document.toPlainText().trim();

    if (title.isEmpty && plainText.isEmpty) {
      if (showFeedback) {
        CustomToast.showInfo('Empty note', 'Add a title or some content before saving.');
      }
      return false;
    }

    final now = DateTime.now();
    final notifier = ref.read(notesControllerProvider.notifier);
    NoteModel? saved;

    if (_activeNoteKey != null && widget.note != null) {
      final updated = widget.note!.copyWith(
        title: title,
        content: deltaJson,
        colorKey: _colorKey.value,
        category: _category.value,
        isPinned: _isPinned.value,
        updatedAt: now,
      );
      saved = await notifier.updateNote(_activeNoteKey!, updated);
    } else {
      final created = NoteModel(
        title: title,
        content: deltaJson,
        createdAt: now,
        updatedAt: now,
        colorKey: _colorKey.value,
        category: _category.value,
        isPinned: _isPinned.value,
      );
      saved = await notifier.createNote(created);
      if (saved?.key is int) {
        _activeNoteKey = saved!.key as int;
        ref.read(notesFilterControllerProvider.notifier).selectNote(_activeNoteKey);
      }
    }

    if (!mounted) return false;

    if (saved != null) {
      _hasChanges.value = false;
      widget.onSaved?.call(saved);
      if (showFeedback) {
        CustomToast.showSuccess('Saved', 'Note saved.');
      }
      return true;
    }
    return false;
  }

  Future<void> _deleteCurrentNote() async {
    final key = _activeNoteKey;
    if (key == null) {
      widget.onDeleted?.call();
      return;
    }

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete note?',
      message: 'This note will be permanently removed from this device.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    final ok = await ref.read(notesControllerProvider.notifier).deleteNote(key);
    if (!mounted) return;
    if (ok) {
      ref.read(notesFilterControllerProvider.notifier).selectNote(null);
      CustomToast.showSuccess('Deleted', 'Note removed.');
      widget.onDeleted?.call();
    }
  }

  Future<void> _openAppearanceSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder:
          (context) => NoteAppearanceSheet(
            selectedColorKey: _colorKey.value,
            selectedCategory: _category.value,
            onColorChanged: (key) {
              _colorKey.value = key;
              _hasChanges.value = true;
            },
            onCategoryChanged: (cat) {
              _category.value = cat;
              _hasChanges.value = true;
            },
          ),
    );
  }

  Future<void> _summarizeCurrentNote() async {
    final plain = _quillController.document.toPlainText().trim();
    if (plain.isEmpty) {
      CustomToast.showInfo('Nothing to summarize', 'Write some content in this note first.');
      return;
    }

    final summary = await AiSummarizeSheet.show(context, initialTitle: _titleController.text.trim(), initialContent: plain);

    if (summary != null && summary.trim().isNotEmpty && mounted) {
      final insertion = '\n\nAI Summary:\n${summary.trim()}\n';
      final length = _quillController.document.length;
      _quillController.document.insert(length > 0 ? length - 1 : 0, insertion);
      _hasChanges.value = true;
      CustomToast.showSuccess('Inserted', 'Summary added to note.');
    }
  }

  Future<void> _shareNote() async {
    try {
      await const ShareService().shareNote(title: _titleController.text, rawContent: jsonEncode(_quillController.document.toDelta().toJson()));
    } catch (e) {
      CustomToast.showError('Share failed', e.toString());
    }
  }

  Future<void> _exportPdf() async {
    try {
      await const PdfExportService().exportAndOpen(
        title: _titleController.text,
        rawContent: jsonEncode(_quillController.document.toDelta().toJson()),
        updatedAt: widget.note?.updatedAt ?? DateTime.now(),
        category: _category.value,
      );
    } catch (e) {
      CustomToast.showError('Export failed', e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ValueListenableBuilder<String>(
      valueListenable: _colorKey,
      builder: (context, colorKey, _) {
        final paperColor = colorKey == AppColors.tintDefault ? colorScheme.surface : AppColors.resolveNoteTint(colorKey, theme.brightness);

        return ColoredBox(
          color: paperColor,
          child: SafeArea(
            top: widget.showBackButton,
            bottom: false,
            child: Column(
              children: [
                _EditorTopBar(
                  showBackButton: widget.showBackButton,
                  isPinnedListenable: _isPinned,
                  hasChangesListenable: _hasChanges,
                  showToolbarListenable: _showToolbar,
                  onBack: () async {
                    if (_hasChanges.value) {
                      await _saveNote(showFeedback: false);
                    }
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  onTogglePin: () {
                    _isPinned.value = !_isPinned.value;
                    _hasChanges.value = true;
                  },
                  onToggleToolbar: () {
                    _showToolbar.value = !_showToolbar.value;
                  },
                  onSummarize: _summarizeCurrentNote,
                  onAppearance: _openAppearanceSheet,
                  onShare: _shareNote,
                  onExportPdf: _exportPdf,
                  onDelete: _deleteCurrentNote,
                  onSave: () => _saveNote(showFeedback: true),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => _editorFocusNode.requestFocus(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _EditorMetaRow(
                                updatedAt: widget.note?.updatedAt ?? DateTime.now(),
                                categoryListenable: _category,
                                onCategoryTap: _openAppearanceSheet,
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _titleController,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.7,
                                  height: 1.15,
                                ),
                                maxLines: null,
                                textCapitalization: TextCapitalization.sentences,
                                decoration: InputDecoration(
                                  hintText: 'Note title',
                                  hintStyle: theme.textTheme.headlineMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.7,
                                  ),
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Expanded(
                                child: RepaintBoundary(
                                  child: DefaultTextStyle(
                                    style: theme.textTheme.bodyLarge!.copyWith(color: colorScheme.onSurface),
                                    child: QuillEditor.basic(
                                      controller: _quillController,
                                      focusNode: _editorFocusNode,
                                      scrollController: _editorScrollController,
                                      config: QuillEditorConfig(
                                        placeholder: 'Start writing...',
                                        padding: const EdgeInsets.only(bottom: 24),
                                        expands: true,
                                        customStyles: DefaultStyles(
                                          h1: DefaultTextBlockStyle(
                                            theme.textTheme.headlineSmall!.copyWith(
                                              color: colorScheme.onSurface,
                                              fontWeight: FontWeight.w700,
                                            ),
                                            const HorizontalSpacing(0, 0),
                                            const VerticalSpacing(12, 4),
                                            const VerticalSpacing(0, 0),
                                            null,
                                          ),
                                          h2: DefaultTextBlockStyle(
                                            theme.textTheme.titleLarge!.copyWith(
                                              color: colorScheme.onSurface,
                                              fontWeight: FontWeight.w700,
                                            ),
                                            const HorizontalSpacing(0, 0),
                                            const VerticalSpacing(10, 4),
                                            const VerticalSpacing(0, 0),
                                            null,
                                          ),
                                          h3: DefaultTextBlockStyle(
                                            theme.textTheme.titleMedium!.copyWith(
                                              color: colorScheme.onSurface,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            const HorizontalSpacing(0, 0),
                                            const VerticalSpacing(8, 2),
                                            const VerticalSpacing(0, 0),
                                            null,
                                          ),
                                          paragraph: DefaultTextBlockStyle(
                                            theme.textTheme.bodyLarge!.copyWith(color: colorScheme.onSurface),
                                            const HorizontalSpacing(0, 0),
                                            const VerticalSpacing(4, 4),
                                            const VerticalSpacing(0, 0),
                                            null,
                                          ),
                                          lists: DefaultListBlockStyle(
                                            theme.textTheme.bodyLarge!.copyWith(color: colorScheme.onSurface),
                                            const HorizontalSpacing(0, 0),
                                            const VerticalSpacing(3, 3),
                                            const VerticalSpacing(0, 0),
                                            null,
                                            null,
                                          ),
                                          quote: DefaultTextBlockStyle(
                                            theme.textTheme.bodyLarge!.copyWith(
                                              color: colorScheme.onSurfaceVariant,
                                              fontStyle: FontStyle.italic,
                                            ),
                                            const HorizontalSpacing(12, 0),
                                            const VerticalSpacing(6, 6),
                                            const VerticalSpacing(0, 0),
                                            BoxDecoration(
                                              border: Border(
                                                left: BorderSide(color: colorScheme.primary, width: 3),
                                              ),
                                            ),
                                          ),
                                          code: DefaultTextBlockStyle(
                                            theme.textTheme.bodyMedium!.copyWith(
                                              fontFamily: 'monospace',
                                              color: colorScheme.onSurface,
                                              height: 1.45,
                                            ),
                                            const HorizontalSpacing(12, 12),
                                            const VerticalSpacing(8, 8),
                                            const VerticalSpacing(4, 4),
                                            BoxDecoration(
                                              color: colorScheme.surfaceContainerLow,
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(color: colorScheme.outline),
                                            ),
                                          ),
                                          inlineCode: InlineCodeStyle(
                                            style: theme.textTheme.bodyMedium!.copyWith(
                                              fontFamily: 'monospace',
                                              color: colorScheme.onSurface,
                                            ),
                                            backgroundColor: colorScheme.surfaceContainerHigh,
                                            radius: const Radius.circular(5),
                                          ),
                                          placeHolder: DefaultTextBlockStyle(
                                            theme.textTheme.bodyLarge!.copyWith(color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                                            const HorizontalSpacing(0, 0),
                                            const VerticalSpacing(4, 4),
                                            const VerticalSpacing(0, 0),
                                            null,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: _showToolbar,
                  builder: (context, visible, _) {
                    if (!visible) {
                      return SizedBox(height: bottomInset);
                    }
                    return SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(14, 4, 14, 10 + bottomInset),
                        child: Container(
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: colorScheme.outline),
                          ),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            child: NoteFormattingToolbar(controller: _quillController),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EditorTopBar extends StatelessWidget {
  final bool showBackButton;
  final ValueNotifier<bool> isPinnedListenable;
  final ValueNotifier<bool> hasChangesListenable;
  final ValueNotifier<bool> showToolbarListenable;
  final VoidCallback onBack;
  final VoidCallback onTogglePin;
  final VoidCallback onToggleToolbar;
  final VoidCallback onSummarize;
  final VoidCallback onAppearance;
  final VoidCallback onShare;
  final VoidCallback onExportPdf;
  final VoidCallback onDelete;
  final VoidCallback onSave;

  const _EditorTopBar({
    required this.showBackButton,
    required this.isPinnedListenable,
    required this.hasChangesListenable,
    required this.showToolbarListenable,
    required this.onBack,
    required this.onTogglePin,
    required this.onToggleToolbar,
    required this.onSummarize,
    required this.onAppearance,
    required this.onShare,
    required this.onExportPdf,
    required this.onDelete,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        children: [
          if (showBackButton) _EditorCircleButton(tooltip: 'Back', icon: Icons.arrow_back_ios_new_rounded, onPressed: onBack),
          const Spacer(),
          ValueListenableBuilder<bool>(
            valueListenable: showToolbarListenable,
            builder:
                (context, visible, _) => _EditorCircleButton(
                  tooltip: visible ? 'Hide formatting bar' : 'Show formatting bar',
                  icon: Icons.text_format_rounded,
                  isActive: visible,
                  onPressed: onToggleToolbar,
                ),
          ),
          const SizedBox(width: 8),
          _EditorCircleButton(tooltip: 'Summarize note', icon: Icons.auto_awesome_outlined, onPressed: onSummarize),
          const SizedBox(width: 8),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              shape: BoxShape.circle,
              border: Border.all(color: colorScheme.outline),
            ),
            child: PopupMenuButton<String>(
              tooltip: 'More actions',
              padding: EdgeInsets.zero,
              icon: Icon(Icons.more_horiz_rounded, size: 20, color: colorScheme.onSurface),
              onSelected: (value) {
                switch (value) {
                  case 'pin':
                    onTogglePin();
                  case 'appearance':
                    onAppearance();
                  case 'share':
                    onShare();
                  case 'pdf':
                    onExportPdf();
                  case 'delete':
                    onDelete();
                }
              },
              itemBuilder:
                  (context) => [
                    PopupMenuItem(
                      value: 'pin',
                      child: ValueListenableBuilder<bool>(
                        valueListenable: isPinnedListenable,
                        builder: (context, pinned, _) => Text(pinned ? 'Unpin note' : 'Pin note'),
                      ),
                    ),
                    const PopupMenuItem(value: 'appearance', child: Text('Note tint & category')),
                    const PopupMenuItem(value: 'share', child: Text('Share note')),
                    const PopupMenuItem(value: 'pdf', child: Text('Export as PDF')),
                    PopupMenuItem(value: 'delete', child: Text('Delete note', style: TextStyle(color: colorScheme.error))),
                  ],
            ),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<bool>(
            valueListenable: hasChangesListenable,
            builder:
                (context, dirty, _) => SizedBox(
                  height: 44,
                  child: FilledButton(
                    onPressed: onSave,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                    ),
                    child: Text(dirty ? 'Save' : 'Done'),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class _EditorCircleButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final bool isActive;
  final VoidCallback onPressed;

  const _EditorCircleButton({required this.tooltip, required this.icon, required this.onPressed, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isActive ? colorScheme.primary : colorScheme.surfaceContainerLowest,
        shape: BoxShape.circle,
        border: Border.all(color: isActive ? colorScheme.primary : colorScheme.outline),
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 18, color: isActive ? colorScheme.onPrimary : colorScheme.onSurface),
      ),
    );
  }
}

class _EditorMetaRow extends StatelessWidget {
  final DateTime updatedAt;
  final ValueNotifier<String> categoryListenable;
  final VoidCallback onCategoryTap;

  const _EditorMetaRow({required this.updatedAt, required this.categoryListenable, required this.onCategoryTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          DateFormatter.formatFull(updatedAt),
          style: theme.textTheme.labelMedium?.copyWith(color: colorScheme.onSurfaceVariant, fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        ValueListenableBuilder<String>(
          valueListenable: categoryListenable,
          builder:
              (context, category, _) => InkWell(
                onTap: onCategoryTap,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: Text(category, style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurface, fontWeight: FontWeight.w600)),
                ),
              ),
        ),
      ],
    );
  }
}
