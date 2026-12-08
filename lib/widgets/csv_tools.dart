import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/mood_provider.dart';

// Dua tombol: salin CSV dan import CSV. Dipakai di AppBar halaman Riwayat.
class CsvTools extends StatelessWidget {
  const CsvTools({super.key});

  Future<void> _import(BuildContext context) async {
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Import CSV'),
        content: TextField(
            controller: ctrl,
            maxLines: 8,
            decoration: const InputDecoration(hintText: 'Tempel isi CSV di sini')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(context, ctrl.text),
              child: const Text('Import')),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty || !context.mounted) return;
    try {
      final n = await context.read<MoodProvider>().importCsv(text);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$n data diimport')));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Format CSV tidak valid (mood dan stres harus 1-5)')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton(
        tooltip: 'Salin CSV',
        icon: const Icon(Icons.copy),
        onPressed: () {
          final csv = context.read<MoodProvider>().exportCsv();
          Clipboard.setData(ClipboardData(text: csv));
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('CSV disalin')));
        },
      ),
      IconButton(
          tooltip: 'Import CSV',
          icon: const Icon(Icons.upload),
          onPressed: () => _import(context)),
    ]);
  }
}
