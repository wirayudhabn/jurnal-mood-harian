import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/mood_entry.dart';
import '../providers/mood_provider.dart';

class ChartScreen extends StatelessWidget {
  const ChartScreen({super.key});

  double _avg(Iterable<int> v) => v.isEmpty ? 0 : v.reduce((a, b) => a + b) / v.length;

  @override
  Widget build(BuildContext context) {
    final all = context.watch<MoodProvider>().entries;
    if (all.isEmpty) {
      return const Center(child: Text('Belum ada data untuk grafik'));
    }

    // 1) Rata-rata per hari (gabungan pagi-siang-sore-malam), 7 hari terakhir.
    final byDate = <DateTime, List<MoodEntry>>{};
    for (final e in all) {
      byDate.putIfAbsent(e.date, () => []).add(e);
    }
    final days = byDate.keys.toList()..sort();
    final last = days.length > 7 ? days.sublist(days.length - 7) : days;

    List<FlSpot> daySpots(int Function(MoodEntry) pick) => [
          for (var i = 0; i < last.length; i++)
            FlSpot(i.toDouble(), _avg(byDate[last[i]]!.map(pick)))
        ];

    // 2) Rata-rata per waktu (pagi/siang/sore/malam) dari semua data.
    final bySlot = {
      for (final s in TimeSlot.values) s: all.where((e) => e.slot == s).toList()
    };

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Rata-rata harian (7 hari terakhir)',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        const _Legend(),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 1.4,
          child: LineChart(LineChartData(
            minY: 1,
            maxY: 5,
            minX: 0,
            maxX: (last.length - 1).clamp(1, 6).toDouble(),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: const AxisTitles(
                  sideTitles:
                      SideTitles(showTitles: true, interval: 1, reservedSize: 28)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i < 0 || i >= last.length) return const SizedBox();
                    return Text('${last[i].day}/${last[i].month}',
                        style: const TextStyle(fontSize: 10));
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                  spots: daySpots((e) => e.mood), isCurved: true, color: Colors.blue),
              LineChartBarData(
                  spots: daySpots((e) => e.stress), isCurved: true, color: Colors.red),
            ],
          )),
        ),
        const SizedBox(height: 28),
        Text('Rata-rata per waktu (semua data)',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        const _Legend(),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 1.6,
          child: BarChart(BarChartData(
            minY: 0,
            maxY: 5,
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: const AxisTitles(
                  sideTitles:
                      SideTitles(showTitles: true, interval: 1, reservedSize: 28)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) => Text(TimeSlot.values[v.toInt()].label,
                      style: const TextStyle(fontSize: 11)),
                ),
              ),
            ),
            barGroups: [
              for (final s in TimeSlot.values)
                BarChartGroupData(x: s.index, barRods: [
                  BarChartRodData(
                      toY: _avg(bySlot[s]!.map((e) => e.mood)),
                      color: Colors.blue,
                      width: 12),
                  BarChartRodData(
                      toY: _avg(bySlot[s]!.map((e) => e.stress)),
                      color: Colors.red,
                      width: 12),
                ]),
            ],
          )),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();
  @override
  Widget build(BuildContext context) => const Row(children: [
        Icon(Icons.circle, size: 12, color: Colors.blue),
        Text(' Mood   '),
        Icon(Icons.circle, size: 12, color: Colors.red),
        Text(' Stres'),
      ]);
}
