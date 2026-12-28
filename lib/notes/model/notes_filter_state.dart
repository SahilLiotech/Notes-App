import 'package:flutter/foundation.dart';
import 'package:notes_app/core/config/app_constants.dart';

enum NotesSortOrder { newestFirst, oldestFirst, titleAsc }

enum NotesViewMode { grid, list }

@immutable
class NotesFilterState {
  final String searchQuery;
  final String selectedCategory;
  final NotesSortOrder sortOrder;
  final NotesViewMode viewMode;
  final int? selectedNoteKey;

  const NotesFilterState({
    this.searchQuery = '',
    this.selectedCategory = AppConstants.categoryAll,
    this.sortOrder = NotesSortOrder.newestFirst,
    this.viewMode = NotesViewMode.grid,
    this.selectedNoteKey,
  });

  NotesFilterState copyWith({
    String? searchQuery,
    String? selectedCategory,
    NotesSortOrder? sortOrder,
    NotesViewMode? viewMode,
    int? selectedNoteKey,
    bool clearSelectedNote = false,
  }) {
    return NotesFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      sortOrder: sortOrder ?? this.sortOrder,
      viewMode: viewMode ?? this.viewMode,
      selectedNoteKey: clearSelectedNote ? null : (selectedNoteKey ?? this.selectedNoteKey),
    );
  }
}
