import 'package:hive_ce/hive_ce.dart';
import 'package:notes_app/core/config/app_constants.dart';
import 'package:notes_app/core/error/app_exception.dart';
import 'package:notes_app/notes/model/note_model.dart';

class NotesRepository {
  final Box<NoteModel> _box;

  NotesRepository(this._box);

  factory NotesRepository.fromDefaultBox() {
    return NotesRepository(Hive.box<NoteModel>(AppConstants.notesBoxName));
  }

  List<NoteModel> getAllNotes() {
    try {
      return _box.values.toList(growable: false);
    } catch (e) {
      throw StorageException('Failed to load notes from storage.', cause: e);
    }
  }

  Future<NoteModel> createNote(NoteModel note) async {
    try {
      await _box.add(note);
      return note;
    } catch (e) {
      throw StorageException('Failed to save note.', cause: e);
    }
  }

  Future<NoteModel> updateNote(int key, NoteModel note) async {
    try {
      await _box.put(key, note);
      return _box.get(key) ?? note;
    } catch (e) {
      throw StorageException('Failed to update note.', cause: e);
    }
  }

  Future<void> deleteNote(int key) async {
    try {
      await _box.delete(key);
    } catch (e) {
      throw StorageException('Failed to delete note.', cause: e);
    }
  }

  Future<NoteModel> togglePin(NoteModel note) async {
    final key = note.key;
    if (key is! int) {
      throw const StorageException('Cannot pin an unsaved note.');
    }
    final updated = note.copyWith(isPinned: !note.isPinned, updatedAt: DateTime.now());
    return updateNote(key, updated);
  }
}
