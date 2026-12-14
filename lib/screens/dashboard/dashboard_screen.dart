import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/auth_provider.dart';
import '../../providers/finance_provider.dart';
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

    return Consumer2<FinanceProvider, AuthProvider>(
      builder: (context, finance, auth, child) {
        if (finance.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final userName = auth.currentUser?.name ?? 'Pengguna';
        final initialBalance = auth.currentUser?.initialBalance ?? 0.0;
        final mainBalance = finance.getMainBalance(initialBalance);
        final monthlyIncome = finance.getTotalIncome(thisMonthOnly: true);
        final monthlyExpense = finance.getTotalExpense(thisMonthOnly: true);
        final totalSavings = finance.getTotalSavingsAccumulated();

        final recentTransactions = finance.transactions.take(5).toList();
        final expenseMap = finance.getExpenseByCategoryMap(currentMonthOnly: true);
        final dailyComparison = finance.getDailyComparisonData(days: 7);

        return Container(
          decoration: BoxDecoration(
            gradient: isDark ? null : AppColors.softGreenGradient,
            color: isDark ? AppColors.darkBackground : null,
          ),
          child: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                await finance.loadAllData();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header greeting
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.primary.withOpacity(0.2) : AppColors.primaryLight,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  Icons.person_rounded,
                                  color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Halo, $userName 👋',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? Colors.white : AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Atur keuanganmu hari ini dengan rapi',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark ? Colors.white60 : AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCard : AppColors.lightCard,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark ? Colors.white12 : AppColors.borderLight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isDark ? Colors.black26 : AppColors.primaryDark.withOpacity(0.06),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.notifications_none_rounded,
                              size: 21,
                              color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                            ),
                            onPressed: () {
                              onNavigateToTab(4);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Wallet / Main Summary Card
                    SummaryCard(
                      mainBalance: mainBalance,
                      monthlyIncome: monthlyIncome,
                      monthlyExpense: monthlyExpense,
                      totalSavings: totalSavings,
                    ),
                    const SizedBox(height: 18),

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
                    const SizedBox(height: 22),

                    // Charts Section
                    _buildSectionHeader(context, 'Ringkasan Grafik Keuangan', () {
                      onNavigateToTab(3);
                    }, isDark),
                    const SizedBox(height: 10),

                    _buildChartsOverview(
                      context,
                      expenseMap: expenseMap,
                      dailyComparison: dailyComparison,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 22),

                    // Recent Transactions Header
                    _buildSectionHeader(context, 'Transaksi Terbaru', () {
                      onNavigateToTab(1);
                    }, isDark),
                    const SizedBox(height: 8),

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
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, VoidCallback onViewAll, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        TextButton(
          onPressed: onViewAll,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primaryDark,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          ),
          child: Row(
            children: [
              Text(
                'Lihat Semua',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
              ),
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.08) : AppColors.borderLight,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : AppColors.primaryDark.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.primary.withOpacity(0.2) : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.pie_chart_rounded,
                  color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Pengeluaran Bulan Ini',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (totalExpense <= 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Belum ada data pengeluaran bulan ini.',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white54 : AppColors.textSecondary,
                ),
              ),
            )
          else
            SizedBox(
              height: 164,
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 32,
                        sections: _buildPieChartSections(expenseMap, totalExpense),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 6,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _buildPieLegend(expenseMap, isDark),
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

  List<Widget> _buildPieLegend(Map<String, double> expenseMap, bool isDark) {
    const colors = AppIcons.availableColors;
    int idx = 0;

    return expenseMap.entries.map((entry) {
      final color = colors[idx % colors.length];
      idx++;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                entry.key,
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Colors.white70 : AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              CurrencyFormat.formatCompact(entry.value),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
