import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/hotspot.dart';
import '../providers/hotspot_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  /// Hitung jumlah hotspot per tanggal (format "dd/MM") dari list hotspot.
  /// Dikelompokkan pakai acq_date biar chart gampang dibaca per hari.
  Map<String, int> _groupByDate(List<Hotspot> hotspots) {
    final counts = <String, int>{};
    final formatter = DateFormat('dd/MM');
    for (final h in hotspots) {
      final key = formatter.format(h.acquiredAt);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik Titik Panas')),
      body: Consumer<HotspotProvider>(
        builder: (context, provider, _) {
          if (provider.status == HotspotLoadStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.hotspots.isEmpty) {
            return const Center(child: Text('Belum ada data hotspot.'));
          }

          final grouped = _groupByDate(provider.hotspots);
          final dates = grouped.keys.toList()..sort();

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total titik panas (terdeteksi): ${provider.hotspots.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                const Text('Jumlah titik panas per tanggal'),
                const SizedBox(height: 12),
                Expanded(
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              if (i < 0 || i >= dates.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(dates[i], style: const TextStyle(fontSize: 10)),
                              );
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: true, reservedSize: 28),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      barGroups: [
                        for (var i = 0; i < dates.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: grouped[dates[i]]!.toDouble(),
                                color: Colors.deepOrange,
                                width: 18,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// TODO lanjutan (opsional):
// - Tambah PieChart breakdown by severity (low/medium/high) pakai h.severity
// - Tambah dropdown untuk filter per wilayah (butuh reverse-geocoding atau
//   bounding box per provinsi — agak advanced, boleh skip dulu)