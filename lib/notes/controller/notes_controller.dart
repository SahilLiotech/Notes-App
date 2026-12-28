import 'package:notes_app/core/error/async_guard.dart';
import 'package:notes_app/notes/model/note_model.dart';
import 'package:notes_app/notes/repository/notes_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notes_controller.g.dart';

@Riverpod(keepAlive: true)
NotesRepository notesRepository(Ref ref) {
  return NotesRepository.fromDefaultBox();
}

@Riverpod(keepAlive: true)
class NotesController extends _$NotesController with AsyncGuard<List<NoteModel>> {
  @override
  FutureOr<List<NoteModel>> build() {
    return ref.watch(notesRepositoryProvider).getAllNotes();
  }

  Future<NoteModel?> createNote(NoteModel note) async {
    NoteModel? created;
    final ok = await guardSilent(() async {
      final repo = ref.read(notesRepositoryProvider);
      created = await repo.createNote(note);
      return repo.getAllNotes();
    });
    return ok ? created : null;
  }

  Future<NoteModel?> updateNote(int key, NoteModel note) async {
    NoteModel? updated;
    final ok = await guardSilent(() async {
      final repo = ref.read(notesRepositoryProvider);
      updated = await repo.updateNote(key, note);
      return repo.getAllNotes();
    });
    return ok ? updated : null;
  }

  Future<bool> deleteNote(int key) async {
    return guardSilent(() async {
      final repo = ref.read(notesRepositoryProvider);
      await repo.deleteNote(key);
      return repo.getAllNotes();
    });
  }

  Future<bool> togglePin(NoteModel note) async {
    return guardSilent(() async {
      final repo = ref.read(notesRepositoryProvider);
      await repo.togglePin(note);
      return repo.getAllNotes();
    });
  }
}
