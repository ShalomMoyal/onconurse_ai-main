import '../../../core/storage/local_store.dart';
import '../domain/task.dart';

class TaskRepository {
  static const _boxName = 'tasks';

  Future<List<Task>> getAll() async {
    final box = await LocalStore.openRecords(_boxName);
    return box.values.map((m) => Task.fromMap(m)).toList();
  }

  Future<void> save(Task task) async {
    final box = await LocalStore.openRecords(_boxName);
    await box.put(task.id, task.toMap());
  }

  Future<void> delete(String id) async {
    final box = await LocalStore.openRecords(_boxName);
    await box.delete(id);
  }
}
