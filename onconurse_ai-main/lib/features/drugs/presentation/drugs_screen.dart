import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/drug.dart';
import 'drugs_provider.dart';
import 'widgets/drug_form_dialog.dart';

class DrugsScreen extends ConsumerWidget {
  const DrugsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drugsAsync = ref.watch(drugsProvider);

    return AppScaffold(
      title: 'מאגר תרופות',
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            final drugs = ref.read(drugsProvider).value ?? [];
            showSearch(
              context: context,
              delegate: DrugSearchDelegate(drugs, ref),
            );
          },
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addDrug(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('תרופה חדשה'),
      ),
      child: drugsAsync.when(
        data: (drugs) => drugs.isEmpty
            ? const EmptyState(
                icon: Icons.medication_outlined,
                title: 'המאגר ריק',
                message: 'לחצי על "תרופה חדשה" כדי להוסיף.',
              )
            : ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: drugs.length,
          itemBuilder: (context, index) {
            final d = drugs[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                leading: CircleAvatar(
                  backgroundColor:
                      Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    d.genericName.isEmpty ? '?' : d.genericName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                title: Text(
                  d.displayName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(d.classification),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 20),
                      onSelected: (value) => value == 'edit'
                          ? _editDrug(context, ref, d)
                          : _deleteDrug(context, ref, d),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('עריכה')),
                        PopupMenuItem(value: 'delete', child: Text('מחיקה')),
                      ],
                    ),
                    const Icon(Icons.expand_more),
                  ],
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _Line('דגשים סיעודיים', d.nursingPoints),
                  _Line('שכיחות', d.commonEffects),
                  _Line('חמורות', d.seriousEffects, color: Theme.of(context).colorScheme.error),
                ],
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('שגיאה בטעינת הנתונים: $err')),
      ),
    );
  }

  Future<void> _addDrug(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<Drug>(
      context: context,
      builder: (_) => const DrugFormDialog(),
    );
    if (result != null) {
      await ref.read(drugsProvider.notifier).addDrug(
            genericName: result.genericName,
            brandName: result.brandName,
            classification: result.classification,
            nursingPoints: result.nursingPoints,
            commonEffects: result.commonEffects,
            seriousEffects: result.seriousEffects,
          );
    }
  }

  Future<void> _editDrug(BuildContext context, WidgetRef ref, Drug drug) async {
    final result = await showDialog<Drug>(
      context: context,
      builder: (_) => DrugFormDialog(drug: drug),
    );
    if (result != null) {
      await ref.read(drugsProvider.notifier).updateDrug(result);
    }
  }

  Future<void> _deleteDrug(BuildContext context, WidgetRef ref, Drug drug) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('מחיקת תרופה'),
        content: Text('האם את בטוחה שברצונך למחוק את ${drug.genericName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('ביטול')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('מחיקה')),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(drugsProvider.notifier).deleteDrug(drug.id);
    }
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.text, {this.color});
  final String label, text;
  final Color? color;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$label: ', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            Expanded(child: Text(text)),
          ],
        ),
      );
}

class DrugSearchDelegate extends SearchDelegate {
  DrugSearchDelegate(this.allDrugs, this.ref);
  final List<Drug> allDrugs;
  final WidgetRef ref;

  @override
  List<Widget>? buildActions(BuildContext context) => [
        IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final filtered = allDrugs.where((d) {
      final q = query.toLowerCase();
      return d.genericName.toLowerCase().contains(q) || d.brandName.toLowerCase().contains(q);
    }).toList();

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final d = filtered[index];
        return ListTile(
          title: Text(d.displayName),
          subtitle: Text(d.classification),
          onTap: () {
            close(context, null);
            // In a real app, we might navigate to details or expand.
            // For this UI, we just close and the user sees the main list.
          },
        );
      },
    );
  }
}

