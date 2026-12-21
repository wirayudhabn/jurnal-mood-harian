import 'package:material_ui/material_ui.dart';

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
  int _selectedIndex = 0;

  static const _pages = [
    InputScreen(),
    HistoryScreen(),
    ChartScreen(),
    AiScreen(),
  ];
  static const _titles = [
    'Jurnal Hari Ini',
    'Riwayat',
    'Grafik Mood',
    'Analisis AI',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 1
          ? null
          : AppBar(title: Text(_titles[_selectedIndex])),
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: _pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            selectedIcon: Icon(Icons.edit_note),
            icon: Icon(Icons.edit_note_outlined),
            label: 'Catat',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.history),
            icon: Icon(Icons.history_outlined),
            label: 'Riwayat',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.show_chart),
            icon: Icon(Icons.show_chart_outlined),
            label: 'Grafik',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.auto_awesome),
            icon: Icon(Icons.auto_awesome_outlined),
            label: 'AI',
          ),
        ],
      ),
    );
  }
}
