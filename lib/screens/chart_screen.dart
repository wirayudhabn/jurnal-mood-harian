import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/mood_entry.dart';
import '../providers/mood_provider.dart';

class ChartScreen extends StatelessWidget {
  const ChartScreen({super.key});

  double _average(Iterable<int> values) {
    return values.isEmpty ? 0 : values.reduce((a, b) => a + b) / values.length;
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<MoodProvider>().entries;
    if (all.isEmpty) return const _EmptyChart();

    final byDate = <DateTime, List<MoodEntry>>{};
    for (final entry in all) {
      byDate.putIfAbsent(entry.date, () => []).add(entry);
    }
    final days = byDate.keys.toList()..sort();
    final lastDays = days.length > 7 ? days.sublist(days.length - 7) : days;

    List<FlSpot> daySpots(int Function(MoodEntry) pick) => [
      for (var i = 0; i < lastDays.length; i++)
        FlSpot(i.toDouble(), _average(byDate[lastDays[i]]!.map(pick))),
    ];

    final bySlot = {
      for (final slot in TimeSlot.values)
        slot: all.where((entry) => entry.slot == slot).toList(),
    };
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        Text(
          'Lihat tren mood dan stres',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Rata-rata tujuh hari terakhir dan pola berdasarkan waktu.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        _ChartCard(
          title: 'Rata-rata harian',
          description: 'Nilai 1–5 untuk tujuh hari terakhir.',
          child: Column(
            children: [
              const _Legend(),
              const SizedBox(height: 16),
              AspectRatio(
                aspectRatio: 1.35,
                child: LineChart(
                  _dailyChart(
                    lastDays,
                    daySpots((entry) => entry.mood),
                    daySpots((entry) => entry.stress),
                    colors,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _ChartCard(
          title: 'Rata-rata per waktu',
          description: 'Bandingkan mood dan stres dari semua jurnal.',
          child: Column(
            children: [
              const _Legend(),
              const SizedBox(height: 16),
              AspectRatio(
                aspectRatio: 1.45,
                child: BarChart(_slotChart(bySlot, colors)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  LineChartData _dailyChart(
    List<DateTime> days,
    List<FlSpot> moodSpots,
    List<FlSpot> stressSpots,
    ColorScheme colors,
  ) {
    return LineChartData(
      minY: 1,
      maxY: 5,
      minX: 0,
      maxX: (days.length - 1).clamp(1, 6).toDouble(),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 1,
        getDrawingHorizontalLine: (_) =>
            FlLine(color: colors.outlineVariant, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            reservedSize: 28,
            getTitlesWidget: (value, _) => Text(
              value.toInt().toString(),
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            reservedSize: 28,
            getTitlesWidget: (value, _) {
              final index = value.toInt();
              if (index < 0 || index >= days.length) {
                return const SizedBox();
              }
              return Text(
                '${days[index].day}/${days[index].month}',
                style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: moodSpots,
          isCurved: true,
          barWidth: 3,
          color: colors.primary,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: colors.primary.withValues(alpha: 0.10),
          ),
        ),
        LineChartBarData(
          spots: stressSpots,
          isCurved: true,
          barWidth: 3,
          color: colors.error,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: colors.error.withValues(alpha: 0.08),
          ),
        ),
      ],
    );
  }

  BarChartData _slotChart(
    Map<TimeSlot, List<MoodEntry>> bySlot,
    ColorScheme colors,
  ) {
    return BarChartData(
      minY: 0,
      maxY: 5,
      alignment: BarChartAlignment.spaceAround,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 1,
        getDrawingHorizontalLine: (_) =>
            FlLine(color: colors.outlineVariant, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            reservedSize: 28,
            getTitlesWidget: (value, _) => Text(
              value.toInt().toString(),
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            getTitlesWidget: (value, _) {
              final index = value.toInt();
              if (index < 0 || index >= TimeSlot.values.length) {
                return const SizedBox();
              }
              return Text(
                TimeSlot.values[index].label,
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              );
            },
          ),
        ),
      ),
      barGroups: [
        for (final slot in TimeSlot.values)
          BarChartGroupData(
            x: slot.index,
            barRods: [
              BarChartRodData(
                toY: _average(bySlot[slot]!.map((entry) => entry.mood)),
                color: colors.primary,
                width: 12,
                borderRadius: BorderRadius.circular(6),
              ),
              BarChartRodData(
                toY: _average(bySlot[slot]!.map((entry) => entry.stress)),
                color: colors.error,
                width: 12,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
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

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendItem(color: colors.primary, label: 'Mood'),
        const SizedBox(width: 20),
        _LegendItem(color: colors.error, label: 'Stres'),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insert_chart_outlined, size: 72, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              'Belum ada data grafik',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Isi jurnal di tab Catat untuk mulai melihat tren mood dan stres.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
