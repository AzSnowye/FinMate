import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'dart:io';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../utils/date_format.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String _selectedTimeframe = 'monthly'; // 'daily', 'weekly', 'monthly', 'all'

  Future<void> _exportCSV(FinanceProvider finance) async {
    try {
      List<List<dynamic>> rows = [];
      rows.add(['ID', 'Judul', 'Nominal', 'Tipe', 'Kategori', 'Tanggal', 'Catatan']);

      for (var tx in finance.transactions) {
        rows.add([
          tx.id,
          tx.title,
          tx.amount,
          tx.type,
          tx.categoryName,
          tx.date.toIso8601String(),
          tx.note,
        ]);
      }

      String csvData = const ListToCsvConverter().convert(rows);
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/laporan_keuangan_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File(path);
      await file.writeAsString(csvData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Laporan CSV berhasil diekspor ke:\n$path'),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor laporan: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer2<FinanceProvider, SettingsProvider>(
      builder: (context, finance, settings, child) {
        final expenseMap = finance.getExpenseByCategoryMap(
          currentMonthOnly: _selectedTimeframe == 'monthly',
        );

        final totalIncome = finance.getTotalIncome(thisMonthOnly: _selectedTimeframe == 'monthly');
        final totalExpense = finance.getTotalExpense(thisMonthOnly: _selectedTimeframe == 'monthly');
        final netSurplus = totalIncome - totalExpense;

        final dailyData = finance.getDailyComparisonData(days: 7);

        // Find top category
        String topCategory = 'Belum Ada Data';
        double topAmount = 0.0;
        expenseMap.forEach((cat, amt) {
          if (amt > topAmount) {
            topAmount = amt;
            topCategory = cat;
          }
        });

        return Scaffold(
          appBar: AppBar(
            title: const Text('Analisis & Laporan', style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: const Icon(Icons.file_download_outlined),
                tooltip: 'Ekspor CSV',
                onPressed: () => _exportCSV(finance),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Timeframe selector
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      _buildTimeframeTab('Harian', 'daily'),
                      _buildTimeframeTab('Mingguan', 'weekly'),
                      _buildTimeframeTab('Bulanan', 'monthly'),
                      _buildTimeframeTab('Semua', 'all'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Financial Overview Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Total Pemasukan',
                        amount: totalIncome,
                        color: AppColors.income,
                        icon: Icons.arrow_downward,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Total Pengeluaran',
                        amount: totalExpense,
                        color: AppColors.expense,
                        icon: Icons.arrow_upward,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Surplus / Deficit card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: netSurplus >= 0
                        ? AppColors.primary.withOpacity(0.12)
                        : AppColors.danger.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: netSurplus >= 0 ? AppColors.primary : AppColors.danger,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            netSurplus >= 0 ? 'Surplus Keuangan 👍' : 'Defisit Keuangan ⚠️',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: netSurplus >= 0 ? AppColors.primary : AppColors.danger,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Selisih Pemasukan vs Pengeluaran',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                      Text(
                        CurrencyFormat.formatRupiah(netSurplus),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: netSurplus >= 0 ? AppColors.primary : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Top Category Highlight
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.expense.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.star, color: AppColors.expense),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pengeluaran Terbesar',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              topCategory,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        CurrencyFormat.formatRupiah(topAmount),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.expense),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Pie Chart Breakdown per Category
                const Text(
                  'Distribusi Pengeluaran Kategori',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _buildPieChartCard(expenseMap, isDark),
                const SizedBox(height: 24),

                // Bar Chart Income vs Expense
                const Text(
                  'Perbandingan 7 Hari Terakhir',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _buildBarChartCard(dailyData, isDark),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTimeframeTab(String label, String value) {
    final isSelected = _selectedTimeframe == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTimeframe = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: isSelected ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              CurrencyFormat.formatRupiah(amount),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartCard(Map<String, double> expenseMap, bool isDark) {
    final double total = expenseMap.values.fold(0.0, (s, v) => s + v);

    if (total <= 0) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text('Belum ada data pengeluaran.', style: TextStyle(color: Colors.grey)),
      );
    }

    const colors = AppIcons.availableColors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 36,
                sections: expenseMap.entries.map((entry) {
                  final idx = expenseMap.keys.toList().indexOf(entry.key);
                  final color = colors[idx % colors.length];
                  final pct = (entry.value / total) * 100;

                  return PieChartSectionData(
                    color: color,
                    value: entry.value,
                    title: '${pct.toStringAsFixed(0)}%',
                    radius: 42,
                    titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                  );
                }).toList(),
              ),
            ),
          ),
          const Divider(height: 24),
          ...expenseMap.entries.map((entry) {
            final idx = expenseMap.keys.toList().indexOf(entry.key);
            final color = colors[idx % colors.length];
            final pct = (entry.value / total) * 100;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(entry.key, style: const TextStyle(fontSize: 13))),
                  Text('${pct.toStringAsFixed(1)}% ', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  Text(
                    CurrencyFormat.formatRupiah(entry.value),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBarChartCard(List<Map<String, dynamic>> dailyData, bool isDark) {
    double maxVal = 100000;
    for (var d in dailyData) {
      if ((d['income'] as double) > maxVal) maxVal = d['income'] as double;
      if ((d['expense'] as double) > maxVal) maxVal = d['expense'] as double;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      height: 220,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxVal * 1.2,
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  final idx = val.toInt();
                  if (idx >= 0 && idx < dailyData.length) {
                    final dt = dailyData[idx]['date'] as DateTime;
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        AppDateFormat.formatDayMonth(dt).split(',').first,
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: dailyData.asMap().entries.map((entry) {
            final idx = entry.key;
            final data = entry.value;

            return BarChartGroupData(
              x: idx,
              barRods: [
                BarChartRodData(
                  toY: data['income'] as double,
                  color: AppColors.income,
                  width: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: data['expense'] as double,
                  color: AppColors.expense,
                  width: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
