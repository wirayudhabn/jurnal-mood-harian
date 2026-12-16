import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mood_provider.dart';
import '../widgets/csv_tools.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MoodProvider>();
    final items = p.entries;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat'),
        actions: const [CsvTools()],
      ),
      body: items.isEmpty
          ? const Center(child: Text('Belum ada jurnal. Isi dulu di tab Input.'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final e = items[i];
                final d = e.date;
                return Dismissible(
                  key: ValueKey(e.key),
                  background: Container(color: Colors.red),
                  onDismissed: (_) => p.remove(e),
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${e.mood}')),
                    title: Text(
                        '${d.day}/${d.month}/${d.year} • ${e.slot.label}  •  Stres ${e.stress}/5'),
                    subtitle: e.note.isEmpty ? null : Text(e.note),
                  ),
                );
              },
            ),
    );
  }
}
