import 'package:flutter/material.dart';
import '../../domain/drug.dart';

class DrugFormDialog extends StatefulWidget {
  const DrugFormDialog({super.key, this.drug});
  final Drug? drug;

  @override
  State<DrugFormDialog> createState() => _DrugFormDialogState();
}

class _DrugFormDialogState extends State<DrugFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _genericController;
  late final TextEditingController _brandController;
  late final TextEditingController _classController;
  late final TextEditingController _nursingController;
  late final TextEditingController _commonController;
  late final TextEditingController _seriousController;

  @override
  void initState() {
    super.initState();
    _genericController = TextEditingController(text: widget.drug?.genericName);
    _brandController = TextEditingController(text: widget.drug?.brandName);
    _classController = TextEditingController(text: widget.drug?.classification);
    _nursingController = TextEditingController(text: widget.drug?.nursingPoints);
    _commonController = TextEditingController(text: widget.drug?.commonEffects);
    _seriousController = TextEditingController(text: widget.drug?.seriousEffects);
  }

  @override
  void dispose() {
    _genericController.dispose();
    _brandController.dispose();
    _classController.dispose();
    _nursingController.dispose();
    _commonController.dispose();
    _seriousController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.drug == null ? 'תרופה חדשה' : 'עריכת תרופה'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _genericController,
                decoration: const InputDecoration(labelText: 'שם גנרי'),
                validator: (v) => v?.isEmpty ?? true ? 'חובה להזין שם גנרי' : null,
              ),
              TextFormField(
                controller: _brandController,
                decoration: const InputDecoration(labelText: 'שם מסחרי (אופציונלי)'),
              ),
              TextFormField(
                controller: _classController,
                decoration: const InputDecoration(labelText: 'סיווג'),
              ),
              TextFormField(
                controller: _nursingController,
                decoration: const InputDecoration(labelText: 'דגשים סיעודיים'),
                maxLines: 3,
              ),
              TextFormField(
                controller: _commonController,
                decoration: const InputDecoration(labelText: 'תופעות שכיחות'),
              ),
              TextFormField(
                controller: _seriousController,
                decoration: const InputDecoration(labelText: 'תופעות חמורות'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('ביטול'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              final drug = Drug(
                id: widget.drug?.id ?? '',
                genericName: _genericController.text.trim(),
                brandName: _brandController.text.trim(),
                classification: _classController.text.trim(),
                nursingPoints: _nursingController.text.trim(),
                indications: widget.drug?.indications ?? '',
                commonEffects: _commonController.text.trim(),
                seriousEffects: _seriousController.text.trim(),
              );
              Navigator.pop(context, drug);
            }
          },
          child: const Text('שמירה'),
        ),
      ],
    );
  }
}
