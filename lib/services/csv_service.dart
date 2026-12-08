import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import '../models/mood_entry.dart';

class CsvService {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/mood_journal.csv');
  }

  static String encode(List<MoodEntry> entries) {
    final rows = [MoodEntry.header, ...entries.map((e) => e.toRow())];
    return const ListToCsvConverter(eol: '\n').convert(rows);
  }

  static List<MoodEntry> decode(String text) {
    final rows = const CsvToListConverter(eol: '\n').convert(text.replaceAll('\r\n', '\n').trim());
    if (rows.length < 2) return [];
    return rows.skip(1).map(MoodEntry.fromRow).toList();
  }

  Future<List<MoodEntry>> readAll() async {
    final f = await _file();
    if (!await f.exists()) return [];
    return decode(await f.readAsString());
  }

  Future<void> writeAll(List<MoodEntry> entries) async {
    final f = await _file();
    await f.writeAsString(encode(entries));
  }
}
