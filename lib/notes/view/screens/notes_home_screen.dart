import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:notes_app/ai_assistant/view/widgets/ai_generate_sheet.dart';
import 'package:notes_app/ai_assistant/view/widgets/ai_summarize_sheet.dart';
import 'package:notes_app/core/config/app_constants.dart';
import 'package:notes_app/core/services/pdf_export_service.dart';
import 'package:notes_app/core/services/share_service.dart';
import 'package:notes_app/core/theme/theme_controller.dart';
import 'package:notes_app/core/utils/custom_toast.dart';
import 'package:notes_app/core/utils/responsive.dart';
import 'package:notes_app/core/widgets/confirm_dialog.dart';
import 'package:notes_app/core/widgets/empty_state_widget.dart';
import 'package:notes_app/notes/controller/notes_controller.dart';
import 'package:notes_app/notes/controller/notes_filter_controller.dart';
import 'package:notes_app/notes/model/note_model.dart';
import 'package:notes_app/notes/model/notes_filter_state.dart';
import 'package:notes_app/notes/view/screens/note_editor_screen.dart';
import 'package:notes_app/notes/view/widgets/note_card.dart';
import 'package:notes_app/notes/view/widgets/note_editor_pane.dart';
import 'package:notes_app/notes/view/widgets/note_options_sheet.dart';
import 'package:notes_app/notes/view/widgets/notes_filter_bar.dart';

class NotesHomeScreen extends ConsumerStatefulWidget {
  final bool fromSplash;

  const NotesHomeScreen({super.key, this.fromSplash = false});

  @override
  ConsumerState<NotesHomeScreen> createState() => _NotesHomeScreenState();
}

class _NotesHomeScreenState extends ConsumerState<NotesHomeScreen> with SingleTickerProviderStateMixin {
  final ValueNotifier<bool> _isComposingNewInSplit = ValueNotifier<bool>(false);
  late final AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(vsync: this, duration: const Duration(milliseconds: 720), value: widget.fromSplash ? 0.0 : 1.0);
    if (widget.fromSplash) {
      _entranceController.forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entranceController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _isComposingNewInSplit.dispose();
    super.dispose();
  }

  void _openNewNote(Responsive r) {
    if (r.isWideSplit) {
      ref.read(notesFilterControllerProvider.notifier).selectNote(null);
      _isComposingNewInSplit.value = true;
      return;
    }
    Navigator.of(context).push(_buildEditorRoute(const NoteEditorScreen()));
  }

  void _openNote(NoteModel note, Responsive r) {
    if (r.isWideSplit) {
      _isComposingNewInSplit.value = false;
      final key = note.key;
      if (key is int) {
        ref.read(notesFilterControllerProvider.notifier).selectNote(key);
      }
      return;
    }
    Navigator.of(context).push(_buildEditorRoute(NoteEditorScreen(note: note)));
  }

  PageRoute<void> _buildEditorRoute(Widget page) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(curved), child: child),
        );
      },
    );
  }

  Future<void> _openAiGenerate(Responsive r) async {
    final created = await AiGenerateSheet.show(context);
    if (!mounted || created == null) return;
    if (r.isWideSplit && created.key is int) {
      _isComposingNewInSplit.value = false;
      ref.read(notesFilterControllerProvider.notifier).selectNote(created.key as int);
    }
  }

  Future<void> _openAiSummarize({NoteModel? note}) async {
    await AiSummarizeSheet.show(context, initialNote: note, initialTitle: note?.title, initialContent: note?.plainText);
  }

  Future<void> _handleCardOptions(NoteModel note) async {
    final action = await NoteOptionsSheet.show(context, note: note);
    if (!mounted || action == null) return;

    switch (action) {
      case NoteOptionAction.pin:
        await ref.read(notesControllerProvider.notifier).togglePin(note);
      case NoteOptionAction.summarize:
        await _openAiSummarize(note: note);
      case NoteOptionAction.share:
        try {
          await const ShareService().shareNote(title: note.title, rawContent: note.content);
        } catch (e) {
          CustomToast.showError('Share failed', e.toString());
        }
      case NoteOptionAction.exportPdf:
        try {
          await const PdfExportService().exportAndOpen(
            title: note.title,
            rawContent: note.content,
            updatedAt: note.updatedAt,
            category: note.category,
          );
        } catch (e) {
          CustomToast.showError('Export failed', e.toString());
        }
      case NoteOptionAction.delete:
        final confirmed = await ConfirmDialog.show(
          context,
          title: 'Delete note?',
          message: 'This note will be permanently removed from this device.',
        );
        if (!confirmed || !mounted) return;
        final key = note.key;
        if (key is int) {
          final ok = await ref.read(notesControllerProvider.notifier).deleteNote(key);
          if (ok && mounted) {
            final selected = ref.read(notesFilterControllerProvider).selectedNoteKey;
            if (selected == key) {
              ref.read(notesFilterControllerProvider.notifier).selectNote(null);
            }
            CustomToast.showSuccess('Deleted', 'Note removed.');
          }
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<NoteModel>>>(notesControllerProvider, (previous, next) {
      if (next.hasError && previous?.error != next.error) {
        CustomToast.showError('Storage error', next.error.toString());
      }
    });

    return ResponsiveBuilder(
      builder: (context, r) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: r.isWideSplit ? _buildTabletSplitLayout(r) : _buildMobileLayout(r),
            floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
            floatingActionButton:
                r.isWideSplit
                    ? null
                    : AnimatedBuilder(
                      animation: _entranceController,
                      builder: (context, child) {
                        final p = CurvedAnimation(parent: _entranceController, curve: const Interval(0.34, 0.92, curve: Curves.easeOutBack)).value;
                        return Opacity(
                          opacity: p.clamp(0.0, 1.0),
                          child: Transform.translate(
                            offset: Offset(0, (1.0 - p) * 20.0),
                            child: Transform.scale(scale: 0.90 + (p * 0.10), child: child),
                          ),
                        );
                      },
                      child: _FloatingBottomDock(onNewNote: () => _openNewNote(r)),
                    ),
          ),
        );
      },
    );
  }

  Widget _buildMobileLayout(Responsive r) {
    final headerAnim = CurvedAnimation(parent: _entranceController, curve: const Interval(0.0, 0.48, curve: Curves.easeOutCubic));
    final listAnim = CurvedAnimation(parent: _entranceController, curve: const Interval(0.26, 0.88, curve: Curves.easeOutCubic));

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          AnimatedBuilder(
            animation: headerAnim,
            builder:
                (context, child) =>
                    Opacity(opacity: headerAnim.value, child: Transform.translate(offset: Offset(0, (1.0 - headerAnim.value) * -12.0), child: child)),
            child: _WorkspaceHeader(onAiGenerate: () => _openAiGenerate(r), onAiSummarize: () => _openAiSummarize()),
          ),
          NotesFilterBar(entranceAnimation: widget.fromSplash ? _entranceController : null, skipMascotEntry: widget.fromSplash),
          const SizedBox(height: 12),
          Expanded(
            child: AnimatedBuilder(
              animation: listAnim,
              builder:
                  (context, child) =>
                      Opacity(opacity: listAnim.value, child: Transform.translate(offset: Offset(0, (1.0 - listAnim.value) * 18.0), child: child)),
              child: _NotesCollectionView(
                responsive: r,
                onNoteTap: (note) => _openNote(note, r),
                onNoteMoreTap: _handleCardOptions,
                onCreateTap: () => _openNewNote(r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletSplitLayout(Responsive r) {
    return SafeArea(
      bottom: false,
      child: Row(
        children: [
          SizedBox(
            width: r.width >= AppConstants.desktopBreakpoint ? 400 : 350,
            child: Column(
              children: [
                _WorkspaceHeader(
                  onNewNote: () => _openNewNote(r),
                  onAiGenerate: () => _openAiGenerate(r),
                  onAiSummarize: () => _openAiSummarize(),
                  showTabletActions: true,
                ),
                const NotesFilterBar(),
                const SizedBox(height: 12),
                Expanded(
                  child: _NotesCollectionView(
                    responsive: r,
                    onNoteTap: (note) => _openNote(note, r),
                    onNoteMoreTap: _handleCardOptions,
                    onCreateTap: () => _openNewNote(r),
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: ValueListenableBuilder<bool>(
              valueListenable: _isComposingNewInSplit,
              builder: (context, composingNew, _) {
                final selectedKey = ref.watch(notesFilterControllerProvider.select((s) => s.selectedNoteKey));
                final notes = ref.watch(notesControllerProvider).value ?? const <NoteModel>[];
                NoteModel? selectedNote;
                if (selectedKey != null) {
                  for (final n in notes) {
                    if (n.key == selectedKey) {
                      selectedNote = n;
                      break;
                    }
                  }
                }

                if (composingNew && selectedNote == null) {
                  return NoteEditorPane(
                    key: const ValueKey('new_split_note'),
                    onSaved: (_) {
                      _isComposingNewInSplit.value = false;
                    },
                    onDeleted: () {
                      _isComposingNewInSplit.value = false;
                    },
                  );
                }

                if (selectedNote != null) {
                  return NoteEditorPane(key: ValueKey(selectedNote.key), note: selectedNote);
                }

                return _TabletEmptyDetail(onNewNote: () => _openNewNote(r), onAiGenerate: () => _openAiGenerate(r));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkspaceHeader extends ConsumerWidget {
  final VoidCallback? onNewNote;
  final VoidCallback onAiGenerate;
  final VoidCallback onAiSummarize;
  final bool showTabletActions;

  const _WorkspaceHeader({this.onNewNote, required this.onAiGenerate, required this.onAiSummarize, this.showTabletActions = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final viewMode = ref.watch(notesFilterControllerProvider.select((s) => s.viewMode));
    final sortOrder = ref.watch(notesFilterControllerProvider.select((s) => s.sortOrder));

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              AppConstants.appName,
              style: theme.textTheme.headlineMedium?.copyWith(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1.0),
            ),
          ),
          if (showTabletActions && onNewNote != null) ...[
            _CircleHeaderButton(tooltip: 'New note', icon: Icons.add_rounded, onPressed: onNewNote!),
            const SizedBox(width: 8),
          ],
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              shape: BoxShape.circle,
              border: Border.all(color: colorScheme.outline),
            ),
            child: PopupMenuButton<String>(
              tooltip: 'Options',
              offset: const Offset(0, 50),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.tune_rounded, size: 20, color: colorScheme.onSurface),
              onSelected: (value) {
                final filter = ref.read(notesFilterControllerProvider.notifier);
                switch (value) {
                  case 'view':
                    filter.toggleViewMode();
                  case 'newest':
                    filter.setSortOrder(NotesSortOrder.newestFirst);
                  case 'oldest':
                    filter.setSortOrder(NotesSortOrder.oldestFirst);
                  case 'title':
                    filter.setSortOrder(NotesSortOrder.titleAsc);
                  case 'theme':
                    ref.read(themeModeControllerProvider.notifier).toggle(theme.brightness);
                }
              },
              itemBuilder:
                  (context) => [
                    PopupMenuItem(
                      value: 'view',
                      child: _MenuRow(
                        icon: viewMode == NotesViewMode.grid ? Icons.view_agenda_outlined : Icons.grid_view_rounded,
                        label: viewMode == NotesViewMode.grid ? 'List view' : 'Grid view',
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'newest',
                      child: _MenuRow(icon: Icons.schedule_rounded, label: 'Newest first', selected: sortOrder == NotesSortOrder.newestFirst),
                    ),
                    PopupMenuItem(
                      value: 'oldest',
                      child: _MenuRow(icon: Icons.history_rounded, label: 'Oldest first', selected: sortOrder == NotesSortOrder.oldestFirst),
                    ),
                    PopupMenuItem(
                      value: 'title',
                      child: _MenuRow(icon: Icons.sort_by_alpha_rounded, label: 'Title (A–Z)', selected: sortOrder == NotesSortOrder.titleAsc),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'theme',
                      child: _MenuRow(
                        icon: theme.brightness == Brightness.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                        label: theme.brightness == Brightness.dark ? 'Light mode' : 'Dark mode',
                      ),
                    ),
                  ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: colorScheme.primary, shape: BoxShape.circle),
            child: PopupMenuButton<String>(
              tooltip: 'AI tools',
              offset: const Offset(0, 50),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.auto_awesome_rounded, size: 20, color: colorScheme.onPrimary),
              onSelected: (value) {
                if (value == 'generate') {
                  onAiGenerate();
                } else if (value == 'summarize') {
                  onAiSummarize();
                }
              },
              itemBuilder:
                  (context) => const [
                    PopupMenuItem(value: 'generate', child: _MenuRow(icon: Icons.auto_awesome_outlined, label: 'Generate note')),
                    PopupMenuItem(value: 'summarize', child: _MenuRow(icon: Icons.summarize_outlined, label: 'Summarize note')),
                  ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;

  const _MenuRow({required this.icon, required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w600 : FontWeight.w400, color: colorScheme.onSurface))),
        if (selected) Icon(Icons.check_rounded, size: 18, color: colorScheme.primary),
      ],
    );
  }
}

class _CircleHeaderButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  const _CircleHeaderButton({required this.tooltip, required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: colorScheme.surfaceContainerLowest, shape: BoxShape.circle, border: Border.all(color: colorScheme.outline)),
      child: IconButton(onPressed: onPressed, tooltip: tooltip, padding: EdgeInsets.zero, icon: Icon(icon, size: 20, color: colorScheme.onSurface)),
    );
  }
}

/// Centered floating pill action button for mobile.
class _FloatingBottomDock extends StatelessWidget {
  final VoidCallback onNewNote;

  const _FloatingBottomDock({required this.onNewNote});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: FilledButton.icon(
        onPressed: onNewNote,
        icon: const Icon(Icons.add_rounded, size: 22),
        label: const Text('New Note'),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        ),
      ),
    );
  }
}

class _NotesCollectionView extends ConsumerWidget {
  final Responsive responsive;
  final ValueChanged<NoteModel> onNoteTap;
  final ValueChanged<NoteModel> onNoteMoreTap;
  final VoidCallback onCreateTap;

  const _NotesCollectionView({required this.responsive, required this.onNoteTap, required this.onNoteMoreTap, required this.onCreateTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesControllerProvider);
    final filtered = ref.watch(filteredNotesProvider);
    final viewMode = ref.watch(notesFilterControllerProvider.select((s) => s.viewMode));
    final selectedKey = ref.watch(notesFilterControllerProvider.select((s) => s.selectedNoteKey));
    final searchQuery = ref.watch(notesFilterControllerProvider.select((s) => s.searchQuery.trim()));
    final isSearching = searchQuery.isNotEmpty;
    final hasActiveSearch = ref.watch(
      notesFilterControllerProvider.select((s) => s.searchQuery.trim().isNotEmpty || s.selectedCategory != AppConstants.categoryAll),
    );

    if (notesAsync.isLoading && !notesAsync.hasValue) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (filtered.isEmpty) {
      return EmptyStateWidget(
        icon: hasActiveSearch ? Icons.search_off_rounded : Icons.note_alt_outlined,
        title: hasActiveSearch ? 'No matching notes' : 'No notes yet',
        subtitle: hasActiveSearch ? 'Try clearing your search or switching category.' : 'Tap + New Note below or use the AI button above.',
        actionLabel: (!hasActiveSearch && responsive.isWideSplit) ? 'New Note' : null,
        onAction: (!hasActiveSearch && responsive.isWideSplit) ? onCreateTap : null,
      );
    }

    final NoteModel? featuredPinned = !isSearching ? filtered.cast<NoteModel?>().firstWhere((n) => n?.isPinned ?? false, orElse: () => null) : null;
    final remaining = featuredPinned == null ? filtered : filtered.where((n) => n.key != featuredPinned.key).toList();
    final useList = viewMode == NotesViewMode.list || responsive.isWideSplit;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return CustomScrollView(
      slivers: [
        if (featuredPinned != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            sliver: SliverToBoxAdapter(
              child: FeaturedPinnedNoteCard(
                note: featuredPinned,
                isSelected: responsive.isWideSplit && featuredPinned.key == selectedKey,
                onTap: () => onNoteTap(featuredPinned),
                onMoreTap: () => onNoteMoreTap(featuredPinned),
              ),
            ),
          ),
        if (remaining.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isSearching ? 'Search results' : 'Recent notes',
                      style: theme.textTheme.titleSmall?.copyWith(color: colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (!responsive.isWideSplit)
                    IconButton(
                      onPressed: () {
                        ref.read(notesFilterControllerProvider.notifier).toggleViewMode();
                      },
                      tooltip: viewMode == NotesViewMode.grid ? 'Switch to list view' : 'Switch to grid view',
                      icon: Icon(
                        viewMode == NotesViewMode.grid ? Icons.view_agenda_outlined : Icons.grid_view_rounded,
                        size: 20,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 112),
            sliver:
                useList
                    ? SliverList.separated(
                      itemCount: remaining.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final note = remaining[index];
                        return NoteCard(
                          note: note,
                          isCompactList: true,
                          isSearchMatch: isSearching,
                          animationIndex: index,
                          isSelected: responsive.isWideSplit && note.key == selectedKey,
                          onTap: () => onNoteTap(note),
                          onMoreTap: () => onNoteMoreTap(note),
                        );
                      },
                    )
                    : SliverMasonryGrid.count(
                      crossAxisCount: responsive.gridColumns,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childCount: remaining.length,
                      itemBuilder: (context, index) {
                        final note = remaining[index];
                        return NoteCard(
                          note: note,
                          isSelected: false,
                          isSearchMatch: isSearching,
                          animationIndex: index,
                          onTap: () => onNoteTap(note),
                          onMoreTap: () => onNoteMoreTap(note),
                        );
                      },
                    ),
          ),
        ] else
          const SliverPadding(padding: EdgeInsets.only(bottom: 112)),
      ],
    );
  }
}

class _TabletEmptyDetail extends StatelessWidget {
  final VoidCallback onNewNote;
  final VoidCallback onAiGenerate;

  const _TabletEmptyDetail({required this.onNewNote, required this.onAiGenerate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_note_rounded, size: 40, color: colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text('Select a note to read or edit', style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              'Choose a note from the list, or start a fresh one.',
              style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                FilledButton(onPressed: onNewNote, child: const Text('New Note')),
                OutlinedButton(onPressed: onAiGenerate, child: const Text('Generate with AI')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
