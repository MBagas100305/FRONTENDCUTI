// lib/app/pages/cuti_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controllers/cuti_controller.dart';
import '../controllers/statistik_controller.dart';
import '../services/auth_service.dart';
import 'cuti_date_page.dart';

class CutiPage extends StatelessWidget {
  final CutiController controller = Get.put(CutiController());
  final StatistikController statistikController =
      Get.put(StatistikController());
  final AuthService authService = Get.find<AuthService>();

  CutiPage({super.key}) {
    if (authService.isAdmin) {
      statistikController.fetchAllStats();
    }
  }

  // =========================
  // Stepper Pengajuan Cuti
  // =========================
  Widget _buildStepper() {
    return Obx(() {
      int step = controller.currentStep.value;

      Widget buildCircle(int number, bool active, bool done) {
        return CircleAvatar(
          radius: 18,
          backgroundColor: done
              ? Colors.green
              : active
                  ? Colors.blue
                  : Colors.grey.shade400,
          child: done
              ? const Icon(Icons.check, color: Colors.white, size: 18)
              : Text(
                  "$number",
                  style: const TextStyle(color: Colors.white),
                ),
        );
      }

      return Center(
        child: SizedBox(
          width: 240,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              buildCircle(1, step == 1, step > 1),
              Expanded(
                child: Divider(
                    thickness: 2,
                    color: step > 1 ? Colors.blue : Colors.grey.shade300),
              ),
              buildCircle(2, step == 2, step > 2),
              Expanded(
                child: Divider(
                    thickness: 2,
                    color: step > 2 ? Colors.blue : Colors.grey.shade300),
              ),
              buildCircle(3, step == 3, false),
            ],
          ),
        ),
      );
    });
  }

  // =========================
  // Chart Container (styling)
  // =========================
  Widget _chartCard({
    required String title,
    required Widget chart,
    Widget? insight,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            chart,
            if (insight != null) ...[
              const SizedBox(height: 12),
              Divider(color: Colors.grey.shade300),
              const SizedBox(height: 6),
              insight,
            ]
          ],
        ),
      ),
    );
  }

  // =========================
  // Chart Statistik Admin
  // =========================
  Widget _buildChartsAdmin() {
    return Obx(() {
      if (statistikController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (statistikController.divisionLeaveData.isEmpty &&
          statistikController.statusStats.isEmpty &&
          statistikController.topPengaju.isEmpty &&
          statistikController.dailyStats.isEmpty) {
        return const Text("Tidak ada data statistik cuti");
      }

      final totalAll = statistikController.divisionLeaveData
          .fold<int>(0, (sum, item) => sum + item.total);

      return Column(
        children: [
          // -----------------------
          // Pie Chart per Divisi
          // -----------------------
          _chartCard(
  title: "Pengajuan per Divisi",
  chart: Column(
    children: [
      SizedBox(
        height: 220,
        child: PieChart(
          PieChartData(
            borderData: FlBorderData(show: false),
            centerSpaceRadius: 50,
            sectionsSpace: 3,
            sections: statistikController.divisionLeaveData.map((item) {
              final value = item.total.toDouble();
              final percentage =
                  totalAll == 0 ? 0 : (value / totalAll * 100);

              return PieChartSectionData(
                value: value,
                title: "${percentage.toStringAsFixed(1)}%", // cuma persen di chart
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                radius: 70,
                color: Colors.primaries[
                    statistikController.divisionLeaveData.indexOf(item) %
                        Colors.primaries.length],
              );
            }).toList(),
          ),
        ),
      ),
      const SizedBox(height: 10),
      // Legend manual
      Wrap(
        spacing: 12,
        runSpacing: 6,
        children: statistikController.divisionLeaveData.map((item) {
          final color = Colors.primaries[
              statistikController.divisionLeaveData.indexOf(item) %
                  Colors.primaries.length];
          final percentage =
              totalAll == 0 ? 0 : (item.total / totalAll * 100);

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 12, height: 12, color: color),
              const SizedBox(width: 6),
              Text(
                "${item.namaDivisi} (${percentage.toStringAsFixed(1)}%)",
                style: const TextStyle(fontSize: 12),
              ),
            ],
          );
        }).toList(),
      ),
    ],
  ),
  insight: Builder(builder: (_) {
    if (statistikController.divisionLeaveData.isNotEmpty) {
      final top = statistikController.divisionLeaveData.first;
      return Text(
        "📊 Divisi terbanyak: ${top.namaDivisi} (${top.total} pengajuan)",
        style: const TextStyle(fontSize: 14),
      );
    }
    return const SizedBox.shrink();
  }),
),
          // -----------------------
          // Bar Chart Status
          // -----------------------
          _chartCard(
            title: "Status Pengajuan",
            chart: SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  gridData: FlGridData(show: true, horizontalInterval: 1),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        getTitlesWidget: (value, meta) {
                          switch (value.toInt()) {
                            case 0:
                              return const Text("Approved");
                            case 1:
                              return const Text("Pending");
                            case 2:
                              return const Text("Rejected");
                          }
                          return const Text("");
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                        sideTitles:
                            SideTitles(showTitles: true, reservedSize: 30)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [
                      BarChartRodData(
                          toY: statistikController.statusStats['approved']
                                  ?.toDouble() ??
                              0,
                          color: Colors.green,
                          width: 28,
                          borderRadius: BorderRadius.circular(6))
                    ]),
                    BarChartGroupData(x: 1, barRods: [
                      BarChartRodData(
                          toY: statistikController.statusStats['pending']
                                  ?.toDouble() ??
                              0,
                          color: Colors.orange,
                          width: 28,
                          borderRadius: BorderRadius.circular(6))
                    ]),
                    BarChartGroupData(x: 2, barRods: [
                      BarChartRodData(
                          toY: statistikController.statusStats['rejected']
                                  ?.toDouble() ??
                              0,
                          color: Colors.red,
                          width: 28,
                          borderRadius: BorderRadius.circular(6))
                    ]),
                  ],
                ),
              ),
            ),
            insight: Text(
              "✅ ${statistikController.totalApproved} Disetujui, "
              "⏳ ${statistikController.totalPending} Pending, "
              "❌ ${statistikController.totalRejected} Ditolak.",
              style: const TextStyle(fontSize: 14),
            ),
          ),

          // -----------------------
          // Horizontal Bar Chart Top Pengaju
          // -----------------------
          _chartCard(
  title: "Top Pengaju Cuti",
  chart: SizedBox(
    height: 260,
    child: BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(show: true, horizontalInterval: 1),
        borderData: FlBorderData(show: false),
        barGroups: statistikController.topPengaju.entries
            .toList()
            .asMap()
            .entries
            .map((entry) {
          int idx = entry.key;
          int total = entry.value.value;

          return BarChartGroupData(
            x: idx,
            barRods: [
              BarChartRodData(
                toY: total.toDouble(),
                color: Colors.blueAccent,
                width: 24,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
            showingTooltipIndicators: [0],
          );
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
            ),
          ),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                int idx = value.toInt();
                if (idx < statistikController.topPengaju.length) {
                  final nama =
                      statistikController.topPengaju.keys.elementAt(idx);
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      nama,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipPadding: const EdgeInsets.all(6),
            tooltipMargin: 8,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final nama =
                  statistikController.topPengaju.keys.elementAt(group.x.toInt());
              final total = rod.toY.toInt();
  
            },
          ),
        ),
      ),
    ),
  ),
  insight: Builder(builder: (_) {
    if (statistikController.topPengaju.isNotEmpty) {
      final top = statistikController.topPengaju.entries.first;
      return Text(
        "👤 Paling sering: ${top.key} (${top.value} pengajuan)",
        style: const TextStyle(fontSize: 14),
      );
    }
    return const SizedBox.shrink();
  }),
),
        // -----------------------
          // Line Chart Tren Harian
          // -----------------------
          _chartCard(
            title: "Tren Pengajuan Harian",
            chart: SizedBox(
              height: 220,
              child: Obx(() {
                if (statistikController.trenHarian.isEmpty) {
                  return const Center(
                      child: Text("Belum ada data pengajuan harian"));
                }

                final sortedEntries =
                    statistikController.trenHarian.entries.toList()
                      ..sort((a, b) =>
                          DateTime.parse(a.key).compareTo(DateTime.parse(b.key)));

                final spots = sortedEntries.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final total = entry.value.value;
                  return FlSpot(idx.toDouble(), total.toDouble());
                }).toList();

                final labels = sortedEntries.map((e) {
                  try {
                    final date = DateTime.parse(e.key);
                    return "${date.day}/${date.month}";
                  } catch (_) {
                    return e.key;
                  }
                }).toList();

                return LineChart(
                  LineChartData(
                    gridData: FlGridData(show: true, horizontalInterval: 1),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          reservedSize: 28,
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            int idx = value.toInt();
                            if (idx >= 0 && idx < labels.length) {
                              return Text(labels[idx],
                                  style: const TextStyle(fontSize: 10));
                            }
                            return const Text("");
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                          sideTitles:
                              SideTitles(showTitles: true, reservedSize: 30)),
                      rightTitles:
                          AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles:
                          AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        isCurved: true,
                        color: Colors.purple,
                        barWidth: 3,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              Colors.purple.withOpacity(0.4),
                              Colors.transparent
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        spots: spots,
                      ),
                    ],
                  ),
                );
              }),
            ),
            insight: Builder(builder: (_) {
              if (statistikController.trenHarian.isNotEmpty) {
                final peak = statistikController.trenHarian.entries
                    .reduce((a, b) => a.value >= b.value ? a : b);
                return Text(
                  "📈 Puncak pada ${peak.key}: ${peak.value} pengajuan",
                  style: const TextStyle(fontSize: 14),
                );
              }
              return const SizedBox.shrink();
            }),
          ),
        ],
      );
    });
  }

  // =========================
  // Build Halaman
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Cuti'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (authService.isPengaju) ...[
              _buildStepper(),
              const SizedBox(height: 24),
              const Text('Pilih Jenis Cuti',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.saldoList.isEmpty) {
                  return const Center(child: Text('Tidak ada data cuti'));
                }
                return Column(
                  children: controller.saldoList.map((saldo) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      elevation: 1,
                      color: controller.selectedLeaveType.value ==
                              saldo.jenisKey
                          ? Colors.blue[50]
                          : Colors.white,
                      child: ListTile(
                        onTap: () {
                          controller.selectLeaveType(saldo.jenisKey);
                          Get.to(() => CutiDatePage());
                        },
                        leading: const Icon(Icons.event, color: Colors.blue),
                        title: Text(saldo.jenisCuti),
                        subtitle: Text('Sisa: ${saldo.sisaHari} hari'),
                      ),
                    );
                  }).toList(),
                );
              }),
            ],
            // bagian Admin di build method
if (authService.isAdmin) ...[
  const SizedBox(height: 24),
  Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      const Text(
        'Statistik Cuti',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      ElevatedButton.icon(
        onPressed: () {
          // panggil method export CSV detail per karyawan
          statistikController.exportCsvExcel();
        },
        icon: const Icon(Icons.download),
        label: const Text("Download CSV / Excel"),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    ],
  ),
  const SizedBox(height: 16),
  _buildChartsAdmin(),
],

          ],
        ),
      ),
    );
  }
}
