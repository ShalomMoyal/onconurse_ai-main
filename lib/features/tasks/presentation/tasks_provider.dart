import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';

final taskRepositoryProvider = Provider((ref) => TaskRepository());

final tasksProvider = StateNotifierProvider<TasksNotifier, AsyncValue<List<Task>>>((ref) {
  return TasksNotifier(ref.watch(taskRepositoryProvider));
});

class TasksNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  TasksNotifier(this._repository) : super(const AsyncValue.loading()) {
    load();
  }

  final TaskRepository _repository;

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.getAll());
  }

  Future<void> addTask(String title, DateTime? dueDate) async {
    final task = Task(
      id: const Uuid().v4(),
      title: title.trim(),
      dueDate: dueDate,
    );
    await _repository.save(task);
    await load();
  }

  Future<void> toggleTask(Task task) async {
    final updated = task.copyWith(done: !task.done);
    await _repository.save(updated);
    await load();
  }

  Future<void> deleteTask(String id) async {
    await _repository.delete(id);
    await load();
  }
}
