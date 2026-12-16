import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mood_provider.dart';
import '../services/ai_service.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});
  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  String? _result;
  String? _error;
  bool _loading = false;

  Future<void> _run() async {
    final p = context.read<MoodProvider>();
    if (p.entries.isEmpty) {
      setState(() => _error = 'Isi jurnal dulu sebelum dianalisis.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await AiService().analyze(p.exportCsv());
      if (!mounted) return;
      setState(() => _result = r);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FilledButton.icon(
          onPressed: _loading ? null : _run,
          icon: const Icon(Icons.auto_awesome),
          label: Text(_loading ? 'Menganalisis...' : 'Analisis dengan AI'),
        ),
        const SizedBox(height: 16),
        if (_loading) const Center(child: CircularProgressIndicator()),
        if (_error != null)
          Text(_error!, style: const TextStyle(color: Colors.red)),
        if (_result != null) SelectableText(_result!),
      ],
    );
  }
}
