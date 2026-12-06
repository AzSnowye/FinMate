import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/finance_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../utils/date_format.dart';
import '../../widgets/transaction_item.dart';
import '../../widgets/empty_state.dart';
import 'add_edit_transaction_dialog.dart';
import 'manage_categories_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _pickDateRange(FinanceProvider finance) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: finance.selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      finance.setDateRangeFilter(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<FinanceProvider>(
      builder: (context, finance, child) {
        final transactions = finance.transactions;

        double filteredTotalIncome = transactions
            .where((tx) => tx.type == 'income' || tx.type == 'savings_withdraw')
            .fold(0.0, (s, tx) => s + tx.amount);

        double filteredTotalExpense = transactions
            .where((tx) => tx.type == 'expense' || tx.type == 'savings_deposit')
            .fold(0.0, (s, tx) => s + tx.amount);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Transaksi', style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: const Icon(Icons.category_outlined),
                tooltip: 'Kelola Kategori',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ManageCategoriesScreen()),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Reset Filter',
                onPressed: () {
                  _searchController.clear();
                  finance.clearFilters();
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // Search & Filter Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    // Search bar
                    TextField(
                      controller: _searchController,
                      onChanged: (val) => finance.setSearchQuery(val),
                      decoration: InputDecoration(
                        hintText: 'Cari transaksi, kategori, atau catatan...',
                        prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  finance.setSearchQuery('');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: isDark ? AppColors.darkCard : Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Type Filter Pills
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip(
                            label: 'Semua',
                            selected: finance.transactionTypeFilter == 'all',
                            onSelected: (_) => finance.setTransactionTypeFilter('all'),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: 'Pemasukan',
                            selected: finance.transactionTypeFilter == 'income',
                            color: AppColors.income,
                            onSelected: (_) => finance.setTransactionTypeFilter('income'),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: 'Pengeluaran',
                            selected: finance.transactionTypeFilter == 'expense',
                            color: AppColors.expense,
                            onSelected: (_) => finance.setTransactionTypeFilter('expense'),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            label: 'Tabungan',
                            selected: finance.transactionTypeFilter == 'savings_deposit',
                            color: AppColors.savings,
                            onSelected: (_) => finance.setTransactionTypeFilter('savings_deposit'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Date range picker trigger & summary banner
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _pickDateRange(finance),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkCard : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: finance.selectedDateRange != null ? AppColors.primary : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.date_range, size: 16, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      finance.selectedDateRange != null
                                          ? '${AppDateFormat.formatShort(finance.selectedDateRange!.start)} - ${AppDateFormat.formatShort(finance.selectedDateRange!.end)}'
                                          : 'Filter Rentang Tanggal',
                                      style: const TextStyle(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (finance.selectedDateRange != null)
                                    GestureDetector(
                                      onTap: () => finance.setDateRangeFilter(null),
                                      child: const Icon(Icons.close, size: 16, color: Colors.grey),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Filtered totals summary bar
              Container(
                color: isDark ? AppColors.darkCard.withOpacity(0.5) : Colors.grey.shade100,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${transactions.length} Transaksi',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        Text(
                          '+${CurrencyFormat.formatCompact(filteredTotalIncome)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.income),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '-${CurrencyFormat.formatCompact(filteredTotalExpense)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.expense),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Transaction List
              Expanded(
                child: transactions.isEmpty
                    ? EmptyState(
                        title: 'Tidak Ada Transaksi',
                        message: 'Tidak ditemukan transaksi yang sesuai dengan filter Anda.',
                        buttonText: 'Tambah Transaksi Baru',
                        onButtonPressed: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => const AddEditTransactionDialog(),
                          );
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final tx = transactions[index];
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
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => const AddEditTransactionDialog(),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Catat', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required Function(bool) onSelected,
    Color color = AppColors.primary,
  }) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: color.withOpacity(0.2),
      checkmarkColor: color,
      labelStyle: TextStyle(
        color: selected ? color : null,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
