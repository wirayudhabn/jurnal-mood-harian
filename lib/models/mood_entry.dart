// Waktu pengisian dalam satu hari (bukan per jam).
enum TimeSlot {
  pagi('Pagi'),
  siang('Siang'),
  sore('Sore'),
  malam('Malam');

  final String label;
  const TimeSlot(this.label);

  // Tebakan otomatis berdasarkan jam sekarang.
  static TimeSlot now() {
    final h = DateTime.now().hour;
    if (h < 11) return TimeSlot.pagi;
    if (h < 15) return TimeSlot.siang;
    if (h < 18) return TimeSlot.sore;
    return TimeSlot.malam;
  }

  static TimeSlot fromName(String name) =>
      TimeSlot.values.firstWhere((s) => s.name == name.trim().toLowerCase());
}

class MoodEntry {
  final DateTime date; // hanya tanggal (tanpa jam)
  final TimeSlot slot; // pagi / siang / sore / malam
  final int mood; // 1-5
  final int stress; // 1-5
  final String note;

  MoodEntry({
    required DateTime date,
    required this.slot,
    required this.mood,
    required this.stress,
    this.note = '',
  }) : date = DateTime(date.year, date.month, date.day);

  // Kunci unik: satu entri per tanggal + waktu.
  String get key => '${_fmt(date)}-${slot.name}';

  static const header = ['date', 'slot', 'mood', 'stress', 'note'];

  List<dynamic> toRow() => [_fmt(date), slot.name, mood, stress, note];

  factory MoodEntry.fromRow(List<dynamic> r) {
    final mood = int.parse(r[2].toString());
    final stress = int.parse(r[3].toString());
    if (mood < 1 || mood > 5 || stress < 1 || stress > 5) {
      throw const FormatException('mood/stress harus 1-5');
    }
    return MoodEntry(
      date: DateTime.parse(r[0].toString()),
      slot: TimeSlot.fromName(r[1].toString()),
      mood: mood,
      stress: stress,
      note: r.length > 4 ? r[4].toString() : '',
    );
  }

  static String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
