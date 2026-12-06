import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/task.dart';
import 'tasks_provider.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  bool _isCalendarView = false;
  DateTime _selectedDate = DateTime.now();

  Future<void> _add() async {
    final c = TextEditingController();
    DateTime? pickedDate = _isCalendarView ? _selectedDate : null;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('משימה חדשה'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: 'מה המשימה?')),
              const SizedBox(height: 16),
              ListTile(
                title: Text(pickedDate == null ? 'ללא תאריך יעד' : 'תאריך: ${pickedDate!.day}/${pickedDate!.month}/${pickedDate!.year}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: pickedDate ?? DateTime.now(),
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (date != null) setDialogState(() => pickedDate = date);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('ביטול')),
            FilledButton(
              onPressed: () => Navigator.pop(context, {'title': c.text, 'date': pickedDate}),
              child: const Text('הוספה'),
            ),
          ],
        ),
      ),
    );

    if (result != null && result['title'].toString().trim().isNotEmpty) {
      await ref.read(tasksProvider.notifier).addTask(result['title'], result['date']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider);

    return AppScaffold(
      title: 'משימות ותזכורות',
      actions: [
        IconButton(
          icon: Icon(_isCalendarView ? Icons.list : Icons.calendar_month),
          onPressed: () => setState(() => _isCalendarView = !_isCalendarView),
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('משימה חדשה'),
      ),
      child: tasksAsync.when(
        data: (tasks) {
          if (_isCalendarView) {
            return Column(
              children: [
                CalendarDatePicker(
                  initialDate: _selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                  onDateChanged: (date) => setState(() => _selectedDate = date),
                ),
                const Divider(),
                Expanded(
                  child: _buildTaskList(tasks.where((t) {
                    if (t.dueDate == null) return false;
                    return t.dueDate!.year == _selectedDate.year && t.dueDate!.month == _selectedDate.month && t.dueDate!.day == _selectedDate.day;
                  }).toList()),
                ),
              ],
            );
          }
          return _buildTaskList(tasks);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('שגיאה: $err')),
      ),
    );
  }

  Widget _buildTaskList(List<Task> tasks) {
    if (tasks.isEmpty) {
      return const EmptyState(
        icon: Icons.task_alt_outlined,
        title: 'אין משימות להצגה',
        message: 'לחצי על "משימה חדשה" כדי להתחיל.',
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final doneCount = tasks.where((t) => t.done).length;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$doneCount מתוך ${tasks.length} הושלמו',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: doneCount / tasks.length),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                builder: (_, value, __) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: value, minHeight: 8),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final t = tasks[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: CheckboxListTile(
                  value: t.done,
                  title: Text(
                    t.title,
                    style: TextStyle(
                      decoration: t.done ? TextDecoration.lineThrough : null,
                      color: t.done ? scheme.onSurfaceVariant : null,
                    ),
                  ),
                  subtitle: t.dueDate != null
                      ? Text('${t.dueDate!.day}/${t.dueDate!.month}/${t.dueDate!.year}')
                      : null,
                  onChanged: (v) => ref.read(tasksProvider.notifier).toggleTask(t),
                  secondary: IconButton(
                    icon: Icon(Icons.delete_outline, color: scheme.error),
                    onPressed: () => ref.read(tasksProvider.notifier).deleteTask(t.id),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
