import 'package:flutter/material.dart';
import 'stats_screen.dart';
import 'map_screen.dart';
// import 'stats_screen.dart';   // aktifkan setelah kamu buat file ini
// import 'report_screen.dart';  // aktifkan setelah kamu buat file ini

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Tambahkan StatsScreen() & ReportScreen() ke list ini kalau sudah dibuat
  final _screens = const [
    MapScreen(),
    StatsScreen(), // ganti dengan StatsScreen()
    Placeholder(), // ganti dengan ReportScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map), label: 'Peta'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Statistik'),
          NavigationDestination(icon: Icon(Icons.report), label: 'Laporan'),
        ],
      ),
    );
  }
}