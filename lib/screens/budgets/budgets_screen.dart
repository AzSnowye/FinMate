import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/finance_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/budget_progress_card.dart';
import '../../widgets/savings_card.dart';
import '../../widgets/empty_state.dart';
import 'add_edit_budget_dialog.dart';
import '../savings/add_edit_savings_dialog.dart';
import '../savings/deposit_withdraw_savings_dialog.dart';

class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FinanceProvider>(
      builder: (context, finance, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Anggaran & Tabungan', style: TextStyle(fontWeight: FontWeight.bold)),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primaryDark,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: 'Anggaran Bulanan'),
                Tab(text: 'Target Tabungan'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildBudgetsTab(context, finance),
              _buildSavingsTab(context, finance),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            onPressed: () {
              if (_tabController.index == 0) {
                showDialog(
                  context: context,
                  builder: (ctx) => const AddEditBudgetDialog(),
                );
              } else {
                showDialog(
                  context: context,
                  builder: (ctx) => const AddEditSavingsDialog(),
                );
              }
            },
            icon: const Icon(Icons.add),
            label: Text(
              _tabController.index == 0 ? 'Buat Anggaran' : 'Buat Tabungan',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBudgetsTab(BuildContext context, FinanceProvider finance) {
    final budgets = finance.budgets;

    if (budgets.isEmpty) {
      return EmptyState(
        title: 'Belum Ada Anggaran',
        message: 'Buat batasan anggaran untuk mengontrol pengeluaran kategori tertentu.',
        buttonText: 'Tambah Anggaran',
        onButtonPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => const AddEditBudgetDialog(),
          );
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: budgets.length,
      itemBuilder: (context, index) {
        final budget = budgets[index];
        final used = finance.getBudgetUsedAmount(budget);

        return PopupMenuButton<String>(
          offset: const Offset(0, 40),
          onSelected: (val) {
            if (val == 'edit') {
              showDialog(
                context: context,
                builder: (ctx) => AddEditBudgetDialog(budget: budget),
              );
            } else if (val == 'delete') {
              finance.deleteBudget(budget.id!);
            }
          },
          itemBuilder: (ctx) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 18),
                  SizedBox(width: 8),
                  Text('Edit Anggaran'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: AppColors.danger, size: 18),
                  SizedBox(width: 8),
                  Text('Hapus Anggaran', style: TextStyle(color: AppColors.danger)),
                ],
              ),
            ),
          ],
          child: BudgetProgressCard(
            budget: budget,
            usedAmount: used,
          ),
        );
      },
    );
  }

  Widget _buildSavingsTab(BuildContext context, FinanceProvider finance) {
    final savingsGoals = finance.savingsGoals;

    if (savingsGoals.isEmpty) {
      return EmptyState(
        title: 'Belum Ada Target Tabungan',
        message: 'Atur impian finansialmu seperti laptop baru, liburan, atau dana darurat.',
        buttonText: 'Buat Target Tabungan',
        onButtonPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => const AddEditSavingsDialog(),
          );
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: savingsGoals.length,
      itemBuilder: (context, index) {
        final goal = savingsGoals[index];

        return PopupMenuButton<String>(
          onSelected: (val) {
            if (val == 'edit') {
              showDialog(
                context: context,
                builder: (ctx) => AddEditSavingsDialog(savingsGoal: goal),
              );
            } else if (val == 'delete') {
              finance.deleteSavingsGoal(goal.id!);
            }
          },
          itemBuilder: (ctx) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 18),
                  SizedBox(width: 8),
                  Text('Edit Tabungan'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: AppColors.danger, size: 18),
                  SizedBox(width: 8),
                  Text('Hapus Tabungan', style: TextStyle(color: AppColors.danger)),
                ],
              ),
            ),
          ],
          child: SavingsCard(
            savingsGoal: goal,
            onDeposit: () {
              showDialog(
                context: context,
                builder: (ctx) => DepositWithdrawSavingsDialog(goal: goal, initialType: 'deposit'),
              );
            },
            onWithdraw: () {
              showDialog(
                context: context,
                builder: (ctx) => DepositWithdrawSavingsDialog(goal: goal, initialType: 'withdraw'),
              );
            },
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AddEditSavingsDialog(savingsGoal: goal),
              );
            },
          ),
        );
      },
    );
  }
}
