import '../../../core/storage/local_store.dart';
import '../domain/note.dart';

class NoteRepository {
  static const _boxName = 'notes';

  Future<List<Note>> getAll() async {
    final box = await LocalStore.openRecords(_boxName);
    return box.values.map((m) => Note.fromMap(m)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> save(Note note) async {
    final box = await LocalStore.openRecords(_boxName);
    await box.put(note.id, note.toMap());
  }

  Future<void> delete(String id) async {
    final box = await LocalStore.openRecords(_boxName);
    await box.delete(id);
  }
}
