import 'package:material_ui/material_ui.dart';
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
  bool _saving = false;
  final _note = TextEditingController();

  static const _moodLabels = [
    'Sangat buruk',
    'Buruk',
    'Biasa',
    'Baik',
    'Sangat baik',
  ];
  static const _moodIcons = [
    Icons.sentiment_very_dissatisfied_outlined,
    Icons.sentiment_dissatisfied_outlined,
    Icons.sentiment_neutral_outlined,
    Icons.sentiment_satisfied_outlined,
    Icons.sentiment_very_satisfied_outlined,
  ];
  static const _stressLabels = [
    'Rendah',
    'Cukup rendah',
    'Sedang',
    'Cukup tinggi',
    'Sangat tinggi',
  ];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    setState(() => _saving = true);
    try {
      await context.read<MoodProvider>().add(
        MoodEntry(
          date: DateTime.now(),
          slot: _slot,
          mood: _mood.round(),
          stress: _stress.round(),
          note: _note.text.trim(),
        ),
      );
      if (!mounted) return;
      _note.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Jurnal ${_slot.label.toLowerCase()} tersimpan.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Jurnal gagal disimpan: $error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final filled = context.watch<MoodProvider>().hasEntry(
      DateTime.now(),
      _slot,
    );
    final moodIndex = _mood.round() - 1;
    final stressIndex = _stress.round() - 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        Text(
          'Bagaimana perasaanmu hari ini?',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Catat mood, stres, dan hal yang memengaruhi hari ini.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Waktu',
          description: 'Pilih waktu pengisian jurnal.',
          child: SegmentedButton<TimeSlot>(
            selected: {_slot},
            showSelectedIcon: false,
            onSelectionChanged: (values) {
              setState(() => _slot = values.first);
            },
            segments: [
              for (final slot in TimeSlot.values)
                ButtonSegment(
                  value: slot,
                  label: Text(slot.label),
                  icon: Icon(switch (slot) {
                    TimeSlot.pagi => Icons.wb_sunny_outlined,
                    TimeSlot.siang => Icons.light_mode_outlined,
                    TimeSlot.sore => Icons.wb_twilight_outlined,
                    TimeSlot.malam => Icons.nightlight_outlined,
                  }),
                ),
            ],
          ),
        ),
        if (filled) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.tertiaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: colors.onTertiaryContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Waktu ini sudah terisi. Menyimpan akan menggantinya.',
                    style: TextStyle(color: colors.onTertiaryContainer),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Mood',
          description: 'Pilih tingkat mood yang paling mewakili.',
          child: Column(
            children: [
              Icon(_moodIcons[moodIndex], size: 72, color: colors.primary),
              const SizedBox(height: 8),
              Text(
                _moodLabels[moodIndex],
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Semantics(
                label: 'Mood',
                value: '${_mood.round()} dari 5, ${_moodLabels[moodIndex]}',
                slider: true,
                child: Slider(
                  value: _mood,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: _moodLabels[moodIndex],
                  onChanged: (value) => setState(() => _mood = value),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Tingkat stres',
          description: 'Geser dari rendah hingga sangat tinggi.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _stressLabels[stressIndex],
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                label: 'Tingkat stres',
                value:
                    '${_stress.round()} dari 5, ${_stressLabels[stressIndex]}',
                slider: true,
                child: Slider(
                  value: _stress,
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: _stressLabels[stressIndex],
                  onChanged: (value) => setState(() => _stress = value),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: 'Catatan',
          description: 'Tambahkan konteks singkat bila perlu.',
          child: TextField(
            controller: _note,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Catatan (opsional)',
              hintText: 'Contoh: rapat selesai lebih awal',
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.onPrimary,
                  ),
                )
              : const Icon(Icons.save_outlined),
          label: Text(_saving ? 'Menimpan...' : 'Simpan jurnal'),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}
