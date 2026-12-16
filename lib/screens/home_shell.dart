import 'package:flutter/material.dart';
import 'ai_screen.dart';
import 'chart_screen.dart';
import 'history_screen.dart';
import 'input_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;
  static const _pages = [InputScreen(), HistoryScreen(), ChartScreen(), AiScreen()];
  static const _titles = ['Jurnal Hari Ini', 'Riwayat', 'Grafik', 'Analisis AI'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Riwayat punya AppBar sendiri
      appBar: _i == 1 ? null : AppBar(title: Text(_titles[_i])),
      body: SafeArea(child: IndexedStack(index: _i, children: _pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.edit_note), label: 'Input'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Grafik'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'AI'),
        ],
      ),
    );
  }
}
