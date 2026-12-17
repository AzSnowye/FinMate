import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/debt_model.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../utils/date_format.dart';
import '../../widgets/empty_state.dart';
import 'add_edit_debt_dialog.dart';
import 'pay_debt_dialog.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer2<FinanceProvider, SettingsProvider>(
      builder: (context, finance, settings, child) {
        final payables = finance.debts.where((d) => d.type == 'payable').toList();
        final receivables = finance.debts.where((d) => d.type == 'receivable').toList();
        final totalPayable = finance.getTotalPayableRemaining();
        final totalReceivable = finance.getTotalReceivableRemaining();
        final activeList = _tabController.index == 0 ? payables : receivables;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Hutang & Piutang', style: TextStyle(fontWeight: FontWeight.bold)),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primaryDark,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              tabs: [
                Tab(text: 'Hutang Saya (${payables.length})'),
                Tab(text: 'Piutang (${receivables.length})'),
              ],
            ),
          ),
          body: Column(
            children: [
              // Summary Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: _summaryBox(
                        title: 'Total Hutang',
                        amount: totalPayable,
                        color: AppColors.expense,
                        bg: AppColors.expenseLight,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _summaryBox(
                        title: 'Total Piutang',
                        amount: totalReceivable,
                        color: AppColors.income,
                        bg: AppColors.incomeLight,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildDebtList(context, finance, payables, 'payable', isDark),
                    _buildDebtList(context, finance, receivables, 'receivable', isDark),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: activeList.isEmpty
              ? null
              : FloatingActionButton.extended(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  onPressed: () {
                    final type = _tabController.index == 0 ? 'payable' : 'receivable';
                    showDialog(
                      context: context,
                      builder: (ctx) => AddEditDebtDialog(initialType: type),
                    );
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    _tabController.index == 0 ? 'Catat Hutang' : 'Catat Piutang',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
        );
      },
    );
  }

  Widget _summaryBox({
    required String title,
    required double amount,
    required Color color,
    required Color bg,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
          Text(
            title,
            style: TextStyle(fontSize: 11.5, color: isDark ? Colors.white60 : AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              CurrencyFormat.formatRupiah(amount),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebtList(
    BuildContext context,
    FinanceProvider finance,
    List<DebtModel> list,
    String type,
    bool isDark,
  ) {
    if (list.isEmpty) {
      return EmptyState(
        title: type == 'payable' ? 'Belum Ada Hutang' : 'Belum Ada Piutang',
        message: type == 'payable'
            ? 'Semua hutangmu bersih! Catat di sini jika ada pinjaman.'
            : 'Catat uang yang dipinjam oleh teman atau pihak lain di sini.',
        icon: Icons.request_quote_outlined,
        buttonText: type == 'payable' ? 'Catat Hutang' : 'Catat Piutang',
        onButtonPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => AddEditDebtDialog(initialType: type),
          );
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final debt = list[index];
        final isPayable = debt.type == 'payable';
        final accent = debt.isPaid ? AppColors.income : (isPayable ? AppColors.expense : AppColors.primary);
        final pct = (debt.progress * 100).toStringAsFixed(0);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.08) : AppColors.borderLight,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black26 : AppColors.primaryDark.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? accent.withOpacity(0.18)
                            : (debt.isPaid
                                ? AppColors.primaryLight
                                : (isPayable ? AppColors.expenseLight : AppColors.primarySoft)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        debt.isPaid
                            ? Icons.check_circle_rounded
                            : (isPayable ? Icons.call_made_rounded : Icons.call_received_rounded),
                        color: accent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            debt.personName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            debt.title,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: isDark ? Colors.white60 : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: debt.isPaid ? AppColors.primaryLight : accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        debt.isPaid ? 'Lunas' : '$pct%',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: debt.isPaid ? AppColors.primaryDark : accent,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded, size: 20),
                      onSelected: (val) {
                        if (val == 'edit') {
                          showDialog(
                            context: context,
                            builder: (ctx) => AddEditDebtDialog(debt: debt),
                          );
                        } else if (val == 'delete' && debt.id != null) {
                          finance.deleteDebt(debt.id!);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Hapus', style: TextStyle(color: AppColors.expense)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: debt.progress,
                    minHeight: 7,
                    backgroundColor: isDark ? Colors.white12 : AppColors.primaryLight.withOpacity(0.45),
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sisa: ${CurrencyFormat.formatRupiah(debt.remainingAmount)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: debt.isPaid ? AppColors.income : accent,
                      ),
                    ),
                    Text(
                      'Total: ${CurrencyFormat.formatRupiah(debt.amount)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white60 : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (debt.dueDate != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.event_rounded, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 5),
                      Text(
                        'Jatuh tempo: ${AppDateFormat.formatShort(debt.dueDate!)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Colors.white54 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
                if (!debt.isPaid) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryDark,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => PayDebtDialog(debt: debt),
                        );
                      },
                      icon: const Icon(Icons.payments_outlined, size: 18),
                      label: Text(
                        isPayable ? 'Bayar / Cicil Hutang' : 'Catat Pembayaran Masuk',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
