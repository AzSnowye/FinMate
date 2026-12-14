import 'dart:io';
import 'package:csv/csv.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../utils/date_format.dart';

class RecapScreen extends StatefulWidget {
  const RecapScreen({super.key});

  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<RecapScreen> {
  String _selectedTimeframe = 'monthly'; // 'daily', 'weekly', 'monthly', 'all'

  Future<void> _exportCSV(FinanceProvider finance) async {
    try {
      final List<List<dynamic>> rows = [
        ['ID', 'Judul', 'Nominal', 'Tipe', 'Kategori', 'Rekening', 'Tanggal', 'Catatan'],
        ...finance.transactions.map((tx) => [
              tx.id,
              tx.title,
              tx.amount,
              tx.type,
              tx.categoryName,
              tx.accountName,
              tx.date.toIso8601String(),
              tx.note,
            ]),
      ];

      final csvData = const ListToCsvConverter().convert(rows);
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/rekap_finmate_${DateTime.now().millisecondsSinceEpoch}.csv';
      await File(path).writeAsString(csvData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Rekap CSV berhasil diekspor ke:\n$path'),
            backgroundColor: AppColors.primaryDark,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor rekap: $e')),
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

        final totalBalance = finance.getTotalAccountsBalance();
        final totalIncome = finance.getTotalIncome(thisMonthOnly: _selectedTimeframe == 'monthly');
        final totalExpense = finance.getTotalExpense(thisMonthOnly: _selectedTimeframe == 'monthly');
        final netSurplus = totalIncome - totalExpense;
        final totalPayable = finance.getTotalPayableRemaining();
        final totalReceivable = finance.getTotalReceivableRemaining();

        final dailyData = finance.getDailyComparisonData(days: 7);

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
            title: const Text('Rekap Keuangan', style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.file_download_outlined,
                  color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                ),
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
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark ? Colors.white12 : AppColors.primaryLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      _buildTimeframeTab('Harian', 'daily', isDark),
                      _buildTimeframeTab('Mingguan', 'weekly', isDark),
                      _buildTimeframeTab('Bulanan', 'monthly', isDark),
                      _buildTimeframeTab('Semua', 'all', isDark),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Total Saldo Rekening Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryDark.withOpacity(0.24),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Saldo Rekening',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormat.formatRupiah(totalBalance),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Income & Expense Overview Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Total Pemasukan',
                        amount: totalIncome,
                        color: AppColors.income,
                        badgeBg: AppColors.incomeLight,
                        icon: Icons.arrow_downward_rounded,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Total Pengeluaran',
                        amount: totalExpense,
                        color: AppColors.expense,
                        badgeBg: AppColors.expenseLight,
                        icon: Icons.arrow_upward_rounded,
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
                    gradient: netSurplus >= 0
                        ? LinearGradient(
                            colors: isDark
                                ? [AppColors.primaryDark.withOpacity(0.35), AppColors.primary.withOpacity(0.18)]
                                : [AppColors.primarySoft, AppColors.primaryLight.withOpacity(0.65)],
                          )
                        : null,
                    color: netSurplus >= 0 ? null : AppColors.danger.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: netSurplus >= 0 ? AppColors.primary : AppColors.danger,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              netSurplus >= 0 ? 'Surplus Keuangan 👍' : 'Defisit Keuangan ⚠️',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: netSurplus >= 0
                                    ? (isDark ? AppColors.primaryLight : AppColors.primaryDark)
                                    : AppColors.danger,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Selisih Pemasukan vs Pengeluaran',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? Colors.white60 : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        CurrencyFormat.formatRupiah(netSurplus),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: netSurplus >= 0 ? AppColors.income : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Hutang & Piutang Ringkas
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Sisa Hutang Saya',
                        amount: totalPayable,
                        color: AppColors.expense,
                        badgeBg: AppColors.expenseLight,
                        icon: Icons.call_made_rounded,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        title: 'Sisa Piutang',
                        amount: totalReceivable,
                        color: AppColors.primaryDark,
                        badgeBg: AppColors.primaryLight,
                        icon: Icons.call_received_rounded,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Top Category Highlight
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isDark ? Colors.white12 : AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: isDark ? Colors.black26 : AppColors.primaryDark.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.expense.withOpacity(0.18) : AppColors.expenseLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.star_rounded, color: AppColors.expense),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengeluaran Terbesar',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.white60 : AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              topCategory,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        CurrencyFormat.formatRupiah(topAmount),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.expense,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  'Distribusi Pengeluaran Kategori',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                _buildPieChartCard(expenseMap, isDark),
                const SizedBox(height: 22),

                Text(
                  'Perbandingan 7 Hari Terakhir',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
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

  Widget _buildTimeframeTab(String label, String value, bool isDark) {
    final isSelected = _selectedTimeframe == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTimeframe = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: isSelected ? Colors.white : (isDark ? Colors.white70 : AppColors.primaryDark),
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
    required Color badgeBg,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.white12 : AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : AppColors.primaryDark.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: isDark ? color.withOpacity(0.2) : badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 14),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              CurrencyFormat.formatRupiah(amount),
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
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
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? Colors.white12 : AppColors.borderLight),
        ),
        child: Text(
          'Belum ada data pengeluaran.',
          style: TextStyle(color: isDark ? Colors.white54 : AppColors.textSecondary),
        ),
      );
    }

    const colors = AppIcons.availableColors;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: isDark ? Colors.white12 : AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : AppColors.primaryDark.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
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
                  Expanded(
                    child: Text(
                      entry.key,
                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white : AppColors.textPrimary),
                    ),
                  ),
                  Text(
                    '${pct.toStringAsFixed(1)}% ',
                    style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : AppColors.textSecondary),
                  ),
                  Text(
                    CurrencyFormat.formatRupiah(entry.value),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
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
      padding: const EdgeInsets.all(18),
      height: 230,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: isDark ? Colors.white12 : AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : AppColors.primaryDark.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxVal * 1.2,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: isDark ? Colors.white10 : AppColors.borderLight,
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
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
                        style: TextStyle(fontSize: 10.5, color: isDark ? Colors.white60 : AppColors.textSecondary),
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
                  width: 9,
                  borderRadius: BorderRadius.circular(5),
                ),
                BarChartRodData(
                  toY: data['expense'] as double,
                  color: AppColors.expense,
                  width: 9,
                  borderRadius: BorderRadius.circular(5),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
