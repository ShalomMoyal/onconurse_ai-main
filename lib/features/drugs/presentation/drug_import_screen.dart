import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../data/drug_extraction_service.dart';
import '../domain/drug.dart';
import 'drugs_provider.dart';
import 'widgets/drug_form_dialog.dart';

/// Review screen: nothing is added to the drug list until the nurse approves it.
class DrugImportScreen extends ConsumerStatefulWidget {
  const DrugImportScreen({super.key, required this.drugs, required this.sourceName});
  final List<ExtractedDrug> drugs;
  final String sourceName;

  @override
  ConsumerState<DrugImportScreen> createState() => _DrugImportScreenState();
}

class _DrugImportScreenState extends ConsumerState<DrugImportScreen> {
  late final List<Drug> _items = widget.drugs.map((e) => e.drug).toList();
  late final List<bool> _low = widget.drugs.map((e) => e.lowConfidence).toList();
  late final Set<String> _existing;
  final _selected = <int>{};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final current = ref.read(drugsProvider).value ?? const <Drug>[];
    _existing = current.map((d) => d.genericName.trim().toLowerCase()).toSet();
    for (var i = 0; i < _items.length; i++) {
      if (!_isDuplicate(_items[i])) _selected.add(i);
    }
  }

  bool _isDuplicate(Drug d) => _existing.contains(d.genericName.trim().toLowerCase());

  Future<void> _edit(int i) async {
    final result = await showDialog<Drug>(
      context: context,
      builder: (_) => DrugFormDialog(drug: _items[i]),
    );
    if (result != null) {
      setState(() {
        _items[i] = result;
        _low[i] = false;
      });
    }
  }

  Future<void> _save() async {
    if (_selected.isEmpty || _saving) return;
    setState(() => _saving = true);
    final notifier = ref.read(drugsProvider.notifier);
    var added = 0;
    for (final i in _selected.toList()..sort()) {
      final d = _items[i];
      await notifier.addDrug(
        genericName: d.genericName,
        brandName: d.brandName,
        classification: d.classification,
        nursingPoints: d.nursingPoints,
        indications: d.indications,
        commonEffects: d.commonEffects,
        seriousEffects: d.seriousEffects,
      );
      added++;
    }
    if (mounted) Navigator.of(context).pop(added);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppScaffold(
      title: 'תרופות שנמצאו',
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.sky.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'נמצאו ${_items.length} תרופות ב"${widget.sourceName}". הרשימה חולצה אוטומטית, ולכן יש לעבור עליה ולאמת מול המקור לפני ההוספה.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (_, i) {
                final d = _items[i];
                final dup = _isDuplicate(d);
                return Card(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 8, 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _selected.contains(i),
                          onChanged: (v) => setState(
                              () => v == true ? _selected.add(i) : _selected.remove(i)),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.displayName,
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                                if (d.classification.isNotEmpty)
                                  Text(d.classification,
                                      style: TextStyle(color: scheme.onSurfaceVariant)),
                                if (d.nursingPoints.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(d.nursingPoints,
                                        maxLines: 3, overflow: TextOverflow.ellipsis),
                                  ),
                                if (dup || _low[i])
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Wrap(spacing: 6, runSpacing: 4, children: [
                                      if (dup)
                                        const _Tag('כבר במאגר', AppColors.sky),
                                      if (_low[i])
                                        const _Tag('כדאי לבדוק מול המקור', AppColors.coral),
                                    ]),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'עריכה',
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _edit(i),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _selected.isEmpty || _saving ? null : _save,
                      child: Text(_saving
                          ? 'מוסיפה...'
                          : 'הוספת הנבחרות למאגר (${_selected.length})'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _saving ? null : () => context.pop(0),
                    child: const Text('ביטול'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
      );
}
