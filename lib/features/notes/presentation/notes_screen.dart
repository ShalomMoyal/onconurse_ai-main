import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/note.dart';
import 'notes_provider.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  String _searchQuery = '';

  Future<void> _upsert({Note? note}) async {
    final c = TextEditingController(text: note?.text);
    final text = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(note == null ? 'הערה חדשה' : 'עריכת הערה'),
        content: TextField(controller: c, autofocus: true, maxLines: 6),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ביטול')),
          FilledButton(
            onPressed: () => Navigator.pop(context, c.text),
            child: const Text('שמירה'),
          ),
        ],
      ),
    );

    if (text != null && text.trim().isNotEmpty) {
      if (note == null) {
        await ref.read(notesProvider.notifier).addNote(text);
      } else {
        await ref.read(notesProvider.notifier).updateNote(note.copyWith(text: text.trim()));
      }
    }
  }

  Future<void> _delete(Note note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('מחיקת הערה'),
        content: const Text('האם את בטוחה שברצונך למחוק הערה זו?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('ביטול')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('מחיקה')),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(notesProvider.notifier).deleteNote(note.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesProvider);

    return AppScaffold(
      title: 'מחברת מקצועית',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _upsert(),
        icon: const Icon(Icons.add),
        label: const Text('הערה חדשה'),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: const InputDecoration(
                hintText: 'חיפוש בהערות...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: notesAsync.when(
              data: (notes) {
                final filtered = notes.where((n) => n.text.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
                if (filtered.isEmpty) {
                  return const EmptyState(
                    icon: Icons.edit_note_outlined,
                    title: 'לא נמצאו הערות',
                    message: 'לחצי על "הערה חדשה" כדי להוסיף.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final n = filtered[index];
                    final scheme = Theme.of(context).colorScheme;
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _upsert(note: n),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.text,
                                maxLines: 6,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(height: 1.5),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.schedule, size: 14, color: scheme.onSurfaceVariant),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${n.createdAt.day}/${n.createdAt.month}/${n.createdAt.year}',
                                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: 'מחיקה',
                                    icon: const Icon(Icons.delete_outline, size: 20),
                                    onPressed: () => _delete(n),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('שגיאה: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
