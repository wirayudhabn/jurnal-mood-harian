import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/mood_entry.dart';
import '../providers/mood_provider.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});
  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  TimeSlot _slot = TimeSlot.now();
  double _mood = 3;
  double _stress = 3;
  final _note = TextEditingController();

  static const _moodEmoji = ['😞', '😕', '😐', '🙂', '😄'];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<MoodProvider>().add(MoodEntry(
          date: DateTime.now(),
          slot: _slot,
          mood: _mood.round(),
          stress: _stress.round(),
          note: _note.text.trim(),
        ));
    if (!mounted) return;
    _note.clear();
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jurnal ${_slot.label.toLowerCase()} tersimpan')));
  }

  @override
  Widget build(BuildContext context) {
    final filled = context.watch<MoodProvider>().hasEntry(DateTime.now(), _slot);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Kapan kamu mengisi?',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<TimeSlot>(
          segments: [
            for (final s in TimeSlot.values)
              ButtonSegment(value: s, label: Text(s.label)),
          ],
          selected: {_slot},
          onSelectionChanged: (v) => setState(() => _slot = v.first),
        ),
        if (filled)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Waktu ini sudah terisi hari ini, menyimpan akan menggantinya.',
                style: TextStyle(color: Colors.orange)),
          ),
        const SizedBox(height: 20),
        Text('Bagaimana moodmu?',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Center(
            child: Text(_moodEmoji[_mood.round() - 1],
                style: const TextStyle(fontSize: 56))),
        Slider(
          value: _mood,
          min: 1,
          max: 5,
          divisions: 4,
          label: _mood.round().toString(),
          onChanged: (v) => setState(() => _mood = v),
        ),
        const SizedBox(height: 16),
        Text('Tingkat stres: ${_stress.round()} / 5'),
        Slider(
          value: _stress,
          min: 1,
          max: 5,
          divisions: 4,
          label: _stress.round().toString(),
          onChanged: (v) => setState(() => _stress = v),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _note,
          maxLines: 3,
          decoration: const InputDecoration(
              labelText: 'Catatan (opsional)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: Text('Simpan ${_slot.label}')),
      ],
    );
  }
}
