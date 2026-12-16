import 'package:flutter_test/flutter_test.dart';
import 'package:mood_journal/models/mood_entry.dart';
import 'package:mood_journal/services/csv_service.dart';

void main() {
  test('encode lalu decode menghasilkan data yang sama', () {
    final list = [
      MoodEntry(
          date: DateTime(2026, 11, 20),
          slot: TimeSlot.pagi,
          mood: 4,
          stress: 2,
          note: 'baik, santai'),
      MoodEntry(
          date: DateTime(2026, 11, 20), slot: TimeSlot.malam, mood: 2, stress: 5),
    ];
    final back = CsvService.decode(CsvService.encode(list));
    expect(back.length, 2);
    expect(back[0].slot, TimeSlot.pagi);
    expect(back[0].note, 'baik, santai');
    expect(back[1].slot, TimeSlot.malam);
    expect(back[1].stress, 5);
  });

  test('key unik per tanggal dan waktu', () {
    final a = MoodEntry(date: DateTime(2026, 11, 20), slot: TimeSlot.pagi, mood: 3, stress: 3);
    final b = MoodEntry(date: DateTime(2026, 11, 20), slot: TimeSlot.siang, mood: 3, stress: 3);
    expect(a.key == b.key, false);
  });

  test('CSV kosong menghasilkan list kosong', () {
    expect(CsvService.decode('date,slot,mood,stress,note'), isEmpty);
  });
}
