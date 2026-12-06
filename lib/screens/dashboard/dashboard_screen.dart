import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/quick_action_button.dart';
import '../../widgets/transaction_item.dart';
import '../../widgets/empty_state.dart';
import '../transactions/add_edit_transaction_dialog.dart';
import '../savings/add_edit_savings_dialog.dart';

class DashboardScreen extends StatelessWidget {
  final Function(int) onNavigateToTab;

  const DashboardScreen({super.key, required this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer2<FinanceProvider, SettingsProvider>(
      builder: (context, finance, settings, child) {
        if (finance.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final mainBalance = finance.getMainBalance(settings.initialBalance);
        final monthlyIncome = finance.getTotalIncome(thisMonthOnly: true);
        final monthlyExpense = finance.getTotalExpense(thisMonthOnly: true);
        final totalSavings = finance.getTotalSavingsAccumulated();

        final recentTransactions = finance.transactions.take(5).toList();
        final expenseMap = finance.getExpenseByCategoryMap(currentMonthOnly: true);
        final dailyComparison = finance.getDailyComparisonData(days: 7);

        return RefreshIndicator(
          onRefresh: () async {
            await finance.loadAllData();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header greeting
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, ${settings.userName} 👋',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Atur keuanganmu hari ini dengan rapi',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCard : Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.notifications_none, size: 20),
                      ),
                      onPressed: () {
                        onNavigateToTab(4); // navigate to profile / settings
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Main Summary Card
                SummaryCard(
                  mainBalance: mainBalance,
                  monthlyIncome: monthlyIncome,
                  monthlyExpense: monthlyExpense,
                  totalSavings: totalSavings,
                ),
                const SizedBox(height: 20),

                // Quick Action Buttons
                QuickActionButton(
                  onAddIncome: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => const AddEditTransactionDialog(initialType: 'income'),
                    );
                  },
                  onAddExpense: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => const AddEditTransactionDialog(initialType: 'expense'),
                    );
                  },
                  onAddSavings: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => const AddEditSavingsDialog(),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Charts Section (Income vs Expense & Pie Chart)
                _buildSectionHeader('Ringkasan Grafik Keuangan', () {
                  onNavigateToTab(3); // Navigate to Statistics Tab
                }),
                const SizedBox(height: 12),

                _buildChartsOverview(
                  context,
                  expenseMap: expenseMap,
                  dailyComparison: dailyComparison,
                  isDark: isDark,
                ),
                const SizedBox(height: 24),

                // Recent Transactions Header
                _buildSectionHeader('Transaksi Terbaru', () {
                  onNavigateToTab(1); // Navigate to Transactions Tab
                }),
                const SizedBox(height: 12),

                if (recentTransactions.isEmpty)
                  EmptyState(
                    title: 'Belum Ada Transaksi',
                    message: 'Mulai catat pemasukan dan pengeluaran harianmu sekarang.',
                    buttonText: 'Tambah Transaksi',
                    onButtonPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => const AddEditTransactionDialog(),
                      );
                    },
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recentTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = recentTransactions[index];
                      return TransactionItem(
                        transaction: tx,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AddEditTransactionDialog(transaction: tx),
                          );
                        },
                        onDelete: () {
                          finance.deleteTransaction(tx.id!);
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onViewAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(
          onPressed: onViewAll,
          child: const Row(
            children: [
              Text(
                'Lihat Semua',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(Icons.chevron_right, size: 16, color: AppColors.primary),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChartsOverview(
    BuildContext context, {
    required Map<String, double> expenseMap,
    required List<Map<String, dynamic>> dailyComparison,
    required bool isDark,
  }) {
    final double totalExpense = expenseMap.values.fold(0.0, (s, v) => s + v);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
        ),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.pie_chart, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text(
                'Pengeluaran Bulan Ini',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (totalExpense <= 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Belum ada data pengeluaran bulan ini.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            )
          else
            SizedBox(
              height: 160,
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 32,
                        sections: _buildPieChartSections(expenseMap, totalExpense),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 6,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _buildPieLegend(expenseMap, totalExpense),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(
    Map<String, double> expenseMap,
    double totalExpense,
  ) {
    const colors = AppIcons.availableColors;
    int idx = 0;

    return expenseMap.entries.map((entry) {
      final color = colors[idx % colors.length];
      idx++;
      final pct = (entry.value / totalExpense) * 100;

      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${pct.toStringAsFixed(0)}%',
        radius: 38,
        titleStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  List<Widget> _buildPieLegend(Map<String, double> expenseMap, double totalExpense) {
    const colors = AppIcons.availableColors;
    int idx = 0;

    return expenseMap.entries.map((entry) {
      final color = colors[idx % colors.length];
      idx++;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                entry.key,
                style: const TextStyle(fontSize: 11),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              CurrencyFormat.formatCompact(entry.value),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }).toList();
  }
}
