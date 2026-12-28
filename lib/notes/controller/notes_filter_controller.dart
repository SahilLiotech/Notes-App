import 'package:notes_app/core/config/app_constants.dart';
import 'package:notes_app/notes/controller/notes_controller.dart';
import 'package:notes_app/notes/model/note_model.dart';
import 'package:notes_app/notes/model/notes_filter_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notes_filter_controller.g.dart';

@Riverpod(keepAlive: true)
class NotesFilterController extends _$NotesFilterController {
  @override
  NotesFilterState build() => const NotesFilterState();

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSortOrder(NotesSortOrder order) {
    state = state.copyWith(sortOrder: order);
  }

  void toggleViewMode() {
    final next = state.viewMode == NotesViewMode.grid ? NotesViewMode.list : NotesViewMode.grid;
    state = state.copyWith(viewMode: next);
  }

  void selectNote(int? noteKey) {
    if (noteKey == null) {
      state = state.copyWith(clearSelectedNote: true);
    } else {
      state = state.copyWith(selectedNoteKey: noteKey);
    }
  }
}

@riverpod
List<NoteModel> filteredNotes(Ref ref) {
  final notesAsync = ref.watch(notesControllerProvider);
  final filter = ref.watch(notesFilterControllerProvider);
  final notes = notesAsync.value ?? const <NoteModel>[];

  final query = filter.searchQuery.trim().toLowerCase();
  final category = filter.selectedCategory;

  final filtered =
      notes.where((note) {
        final matchesCategory = category == AppConstants.categoryAll || note.category.toLowerCase() == category.toLowerCase();
        if (!matchesCategory) return false;

        if (query.isEmpty) return true;
        return note.title.toLowerCase().contains(query) ||
            note.plainText.toLowerCase().contains(query) ||
            note.category.toLowerCase().contains(query);
      }).toList();

  filtered.sort((a, b) {
    if (a.isPinned != b.isPinned) {
      return a.isPinned ? -1 : 1;
    }
    return switch (filter.sortOrder) {
      NotesSortOrder.newestFirst => b.updatedAt.compareTo(a.updatedAt),
      NotesSortOrder.oldestFirst => a.updatedAt.compareTo(b.updatedAt),
      NotesSortOrder.titleAsc => a.displayTitle.toLowerCase().compareTo(b.displayTitle.toLowerCase()),
    };
  });

  return filtered;
}

@riverpod
List<String> availableCategories(Ref ref) {
  final notes = ref.watch(notesControllerProvider).value ?? const <NoteModel>[];
  final set = <String>{AppConstants.categoryAll, ...AppConstants.defaultCategories};
  for (final note in notes) {
    final cat = note.category.trim();
    if (cat.isNotEmpty) set.add(cat);
  }
  return set.toList(growable: false);
}
