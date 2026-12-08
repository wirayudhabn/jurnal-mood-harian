import 'package:flutter/foundation.dart';
import '../models/mood_entry.dart';
import '../services/csv_service.dart';

class MoodProvider extends ChangeNotifier {
  final CsvService _csv = CsvService();
  List<MoodEntry> _entries = [];

  List<MoodEntry> get entries => List.unmodifiable(_entries);

  bool hasEntry(DateTime date, TimeSlot slot) {
    final d = DateTime(date.year, date.month, date.day);
    return _entries.any((e) => e.date == d && e.slot == slot);
  }

  Future<void> load() async {
    _entries = await _csv.readAll();
    _sort();
    notifyListeners();
  }

  // Satu entri per (tanggal + waktu). Kalau sama, diganti.
  Future<void> add(MoodEntry e) async {
    _entries.removeWhere((x) => x.key == e.key);
    _entries.add(e);
    _sort();
    await _csv.writeAll(_entries);
    notifyListeners();
  }

  Future<void> remove(MoodEntry e) async {
    _entries.removeWhere((x) => x.key == e.key);
    await _csv.writeAll(_entries);
    notifyListeners();
  }

  String exportCsv() => CsvService.encode(_entries);

  Future<int> importCsv(String text) async {
    final imported = CsvService.decode(text);
    for (final e in imported) {
      _entries.removeWhere((x) => x.key == e.key);
      _entries.add(e);
    }
    _sort();
    await _csv.writeAll(_entries);
    notifyListeners();
    return imported.length;
  }

  // Terbaru dulu: tanggal terbaru, lalu malam -> pagi.
  void _sort() => _entries.sort((a, b) {
        final c = b.date.compareTo(a.date);
        return c != 0 ? c : b.slot.index.compareTo(a.slot.index);
      });
}
