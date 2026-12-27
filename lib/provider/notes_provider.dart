import 'package:material_ui/material_ui.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:notes_app/datasource/notes_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notes_provider.g.dart';

/// Immutable state for the home screen notes list, active filter, and layout mode.
class NotesState {
  final List<NotesModel> notes;
  final String filterCategory;
  final String viewMode;

  const NotesState({
    required this.notes,
    this.filterCategory = 'All',
    this.viewMode = 'Grid',
  });

  NotesState copyWith({
    List<NotesModel>? notes,
    String? filterCategory,
    String? viewMode,
  }) {
    return NotesState(
      notes: notes ?? this.notes,
      filterCategory: filterCategory ?? this.filterCategory,
      viewMode: viewMode ?? this.viewMode,
    );
  }
}

/// Persistent notes list, category filter, and layout mode backed by Hive CE.
@Riverpod(keepAlive: true)
class Notes extends _$Notes {
  Box<NotesModel> get _notesBox => Hive.box<NotesModel>('notes');

  @override
  NotesState build() => NotesState(notes: _notesBox.values.toList());

  void setViewMode(String mode) {
    state = state.copyWith(viewMode: mode);
  }

  void addNote(NotesModel note) {
    _notesBox.add(note);
    state = state.copyWith(notes: _notesBox.values.toList());
  }

  void deleteNote(NotesModel note) {
    _notesBox.delete(note.key);
    state = state.copyWith(notes: _notesBox.values.toList());
  }

  void updateNote(int key, NotesModel note) {
    _notesBox.put(key, note);
    state = state.copyWith(notes: _notesBox.values.toList());
  }

  void searchNotes(String query) {
    if (query.isEmpty) {
      state = state.copyWith(notes: _notesBox.values.toList());
      return;
    }
    final lowerQuery = query.toLowerCase();
    state = state.copyWith(
      notes:
          _notesBox.values
              .where(
                (note) => (note.title ?? '').toLowerCase().contains(lowerQuery),
              )
              .toList(),
    );
  }

  void filterNotes(String category) {
    if (category.isEmpty || category == 'All') {
      state = state.copyWith(
        filterCategory: 'All',
        notes: _notesBox.values.toList(),
      );
      return;
    }
    final lowerCategory = category.toLowerCase();
    state = state.copyWith(
      filterCategory: category,
      notes:
          _notesBox.values
              .where(
                (note) =>
                    (note.category ?? '').toLowerCase().contains(lowerCategory),
              )
              .toList(),
    );
  }

  void sortNotesByDate(String order) {
    final sortedNotes = [...state.notes];
    if (order == 'Old to New') {
      sortedNotes.sort(
        (a, b) => (a.date ?? DateTime(0)).compareTo(b.date ?? DateTime(0)),
      );
    } else {
      sortedNotes.sort(
        (a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)),
      );
    }
    state = state.copyWith(notes: sortedNotes);
  }
}

/// Immutable state for the note creation/editing screen.
class NoteEditorState {
  final Color selectedColor;
  final String selectedCategory;

  const NoteEditorState({
    this.selectedColor = Colors.white,
    this.selectedCategory = 'Personal',
  });

  NoteEditorState copyWith({
    Color? selectedColor,
    String? selectedCategory,
  }) {
    return NoteEditorState(
      selectedColor: selectedColor ?? this.selectedColor,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

/// Transient state for [AddNotesScreen], automatically disposed on close.
@riverpod
class NoteEditor extends _$NoteEditor {
  @override
  NoteEditorState build() => const NoteEditorState();

  void initFromNote({required Color color, required String category}) {
    state = state.copyWith(selectedColor: color, selectedCategory: category);
  }

  void setColor(Color color) {
    state = state.copyWith(selectedColor: color);
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }
}

/// Immutable state for AI summarizer and AI note generator bottom sheets.
class AiToolsState {
  final bool isGenerating;
  final String generatedSummary;
  final String generatedContent;
  final bool showPreview;

  const AiToolsState({
    this.isGenerating = false,
    this.generatedSummary = '',
    this.generatedContent = '',
    this.showPreview = false,
  });

  AiToolsState copyWith({
    bool? isGenerating,
    String? generatedSummary,
    String? generatedContent,
    bool? showPreview,
  }) {
    return AiToolsState(
      isGenerating: isGenerating ?? this.isGenerating,
      generatedSummary: generatedSummary ?? this.generatedSummary,
      generatedContent: generatedContent ?? this.generatedContent,
      showPreview: showPreview ?? this.showPreview,
    );
  }
}

/// Transient state for AI bottom sheets, automatically disposed on close.
@riverpod
class AiTools extends _$AiTools {
  @override
  AiToolsState build() => const AiToolsState();

  void setGenerating(bool value) {
    state = state.copyWith(isGenerating: value);
  }

  void setSummary(String summary) {
    state = state.copyWith(generatedSummary: summary);
  }

  void clearSummary() {
    state = state.copyWith(generatedSummary: '');
  }

  void setGeneratedContent(String content, {bool? showPreview}) {
    state = state.copyWith(
      generatedContent: content,
      showPreview: showPreview,
    );
  }

  void setShowPreview(bool value) {
    state = state.copyWith(showPreview: value);
  }
}
