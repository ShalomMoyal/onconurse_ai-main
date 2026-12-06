import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/note_repository.dart';
import '../domain/note.dart';

final noteRepositoryProvider = Provider((ref) => NoteRepository());

final notesProvider = StateNotifierProvider<NotesNotifier, AsyncValue<List<Note>>>((ref) {
  return NotesNotifier(ref.watch(noteRepositoryProvider));
});

class NotesNotifier extends StateNotifier<AsyncValue<List<Note>>> {
  NotesNotifier(this._repository) : super(const AsyncValue.loading()) {
    load();
  }

  final NoteRepository _repository;

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.getAll());
  }

  Future<void> addNote(String text) async {
    final note = Note(
      id: const Uuid().v4(),
      text: text.trim(),
      createdAt: DateTime.now(),
    );
    await _repository.save(note);
    await load();
  }

  Future<void> updateNote(Note note) async {
    await _repository.save(note);
    await load();
  }

  Future<void> deleteNote(String id) async {
    await _repository.delete(id);
    await load();
  }
}
