import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/kesehatan_controller.dart';

/// VIEW (F3): Halaman Ringkasan Grafik Garis Berat Badan 30 Hari Terakhir.
class KesehatanRingkasanView extends GetView<KesehatanController> {
  const KesehatanRingkasanView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan 30 Hari'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadRingkasan30Hari,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingRingkasan.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorRingkasan.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.cloud_off,
                    size: 56,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorRingkasan.value,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: controller.loadRingkasan30Hari,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final data = controller.ringkasanList;
        if (data.isEmpty) {
          return const Center(
            child: Text('Belum ada data dalam 30 hari terakhir.'),
          );
        }

        final spots = <FlSpot>[];
        double minBerat = data.first.beratKg;
        double maxBerat = data.first.beratKg;
        double totalBerat = 0;
        double totalTidur = 0;

        for (int i = 0; i < data.length; i++) {
          final b = data[i].beratKg;
          spots.add(FlSpot(i.toDouble(), b));
          if (b < minBerat) minBerat = b;
          if (b > maxBerat) maxBerat = b;
          totalBerat += b;
          totalTidur += data[i].jamTidur;
        }

        final avgBerat = totalBerat / data.length;
        final avgTidur = totalTidur / data.length;
        final minY = (minBerat - 2).floorToDouble();
        final maxY = (maxBerat + 2).ceilToDouble();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Grafik Berat Badan (30 Hari Terakhir)',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 20, 20, 12),
                  child: SizedBox(
                    height: 260,
                    child: LineChart(
                      LineChartData(
                        minY: minY < 0 ? 0 : minY,
                        maxY: maxY,
                        gridData: const FlGridData(show: true),
                        borderData: FlBorderData(show: true),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: data.length > 6
                                  ? (data.length / 4).ceilToDouble()
                                  : 1,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 || idx >= data.length) {
                                  return const SizedBox.shrink();
                                }
                                final tgl = data[idx].tanggal;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    '${tgl.day}/${tgl.month}',
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: Theme.of(context).colorScheme.primary,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.15),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ========== Kartu Statistik Ringkas ==========
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Rata-rata Berat',
                      value: '${avgBerat.toStringAsFixed(1)} kg',
                      icon: Icons.analytics_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Rata-rata Tidur',
                      value: '${avgTidur.toStringAsFixed(1)} jam',
                      icon: Icons.bedtime_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Berat Terendah',
                      value: '${minBerat.toStringAsFixed(1)} kg',
                      icon: Icons.arrow_downward,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Berat Tertinggi',
                      value: '${maxBerat.toStringAsFixed(1)} kg',
                      icon: Icons.arrow_upward,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
