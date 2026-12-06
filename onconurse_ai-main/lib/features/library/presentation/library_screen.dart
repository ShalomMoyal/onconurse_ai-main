import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/privacy_notice.dart';
import '../../chat/data/ai_service.dart';
import '../../drugs/data/drug_extraction_service.dart';
import '../../drugs/presentation/drug_import_screen.dart';

class _LibFile {
  const _LibFile(this.name, this.bytes, this.mimeType);
  final String name;
  final Uint8List bytes;
  final String mimeType;
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _maxBytes = 10 * 1024 * 1024;
  final _files = <_LibFile>[];
  final _service = DrugExtractionService();
  bool _busy = false;

  String? _mimeFor(String name) {
    final n = name.toLowerCase();
    if (n.endsWith('.pdf')) return 'application/pdf';
    if (n.endsWith('.docx')) {
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    }
    if (n.endsWith('.jpg') || n.endsWith('.jpeg')) return 'image/jpeg';
    if (n.endsWith('.png')) return 'image/png';
    return null;
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    final file = result?.files.firstOrNull;
    if (file == null) return;
    final bytes = file.bytes;
    final mime = _mimeFor(file.name);
    if (bytes == null || mime == null) {
      _snack('לא ניתן לקרוא את הקובץ. נסי PDF, DOCX, JPG או PNG.');
      return;
    }
    if (bytes.length > _maxBytes) {
      _snack('הקובץ גדול מ-10MB.');
      return;
    }
    setState(() => _files.add(_LibFile(file.name, bytes, mime)));
  }

  Future<void> _extract(_LibFile f) async {
    if (_busy) return;
    setState(() => _busy = true);
    var dialogOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Expanded(child: Text('קוראת את המסמך ומחפשת תרופות. זה יכול לקחת עד דקה.')),
          ]),
        ),
      ),
    );
    void closeDialog() {
      if (dialogOpen && mounted) {
        dialogOpen = false;
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    try {
      final drugs = await _service.extract(
        filename: f.name,
        bytes: f.bytes,
        mimeType: f.mimeType,
      );
      closeDialog();
      if (!mounted) return;
      if (drugs.isEmpty) {
        _snack('לא נמצאו תרופות במסמך.');
        return;
      }
      final added = await Navigator.of(context).push<int>(
        MaterialPageRoute(
          builder: (_) => DrugImportScreen(drugs: drugs, sourceName: f.name),
        ),
      );
      if (added != null && added > 0 && mounted) {
        _snack('נוספו $added תרופות למאגר.');
      }
    } on AiGatewayException catch (e) {
      closeDialog();
      if (mounted) _snack(e.message);
    } catch (_) {
      closeDialog();
      if (mounted) _snack('אירעה שגיאה בעיבוד המסמך.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  IconData _iconFor(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.pdf')) return Icons.picture_as_pdf_outlined;
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg') || lower.endsWith('.png')) {
      return Icons.image_outlined;
    }
    return Icons.description_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppScaffold(
      title: 'הספרייה המקצועית',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pick,
        icon: const Icon(Icons.upload_file_outlined),
        label: const Text('הוספת מסמך'),
      ),
      child: Column(
        children: [
          const PrivacyNotice(),
          const SizedBox(height: 12),
          Expanded(
            child: _files.isEmpty
                ? const EmptyState(
                    icon: Icons.folder_open_outlined,
                    title: 'עדיין לא נוספו מסמכים',
                    message: 'הוסיפי מחברת או סיכום (PDF, DOCX או תמונה) ואחלץ ממנו את התרופות.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: _files.length,
                    itemBuilder: (_, i) {
                      final f = _files[i];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                CircleAvatar(
                                  backgroundColor: scheme.primary.withValues(alpha: 0.14),
                                  foregroundColor: scheme.primary,
                                  child: Icon(_iconFor(f.name)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(f.name)),
                                IconButton(
                                  tooltip: 'הסרה',
                                  icon: const Icon(Icons.close, size: 20),
                                  onPressed: _busy ? null : () => setState(() => _files.removeAt(i)),
                                ),
                              ]),
                              const SizedBox(height: 8),
                              FilledButton.tonalIcon(
                                onPressed: _busy ? null : () => _extract(f),
                                icon: const Icon(Icons.medication_outlined),
                                label: const Text('חילוץ תרופות למאגר'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
