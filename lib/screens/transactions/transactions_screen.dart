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

        final filteredTotalIncome = transactions
            .where((tx) => tx.type == 'income' || tx.type == 'savings_withdraw')
            .fold(0.0, (s, tx) => s + tx.amount);

        final filteredTotalExpense = transactions
            .where((tx) => tx.type == 'expense' || tx.type == 'savings_deposit')
            .fold(0.0, (s, tx) => s + tx.amount);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Transaksi', style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.category_outlined,
                  color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                ),
                tooltip: 'Kelola Kategori',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ManageCategoriesScreen()),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.refresh_rounded,
                  color: isDark ? Colors.white70 : AppColors.textSecondary,
                ),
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
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: isDark ? Colors.black26 : AppColors.primaryDark.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => finance.setSearchQuery(val),
                        decoration: InputDecoration(
                          hintText: 'Cari transaksi, kategori, atau catatan...',
                          hintStyle: TextStyle(
                            fontSize: 13.5,
                            color: isDark ? Colors.white54 : AppColors.textSecondary,
                          ),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    finance.setSearchQuery('');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: isDark ? Colors.white12 : AppColors.borderLight,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
                          ),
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
                            color: AppColors.primaryDark,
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
                            color: AppColors.primary,
                            onSelected: (_) => finance.setTransactionTypeFilter('savings_deposit'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Date range picker trigger
                    InkWell(
                      onTap: () => _pickDateRange(finance),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: finance.selectedDateRange != null
                              ? (isDark ? AppColors.primary.withOpacity(0.18) : AppColors.primarySoft)
                              : (isDark ? AppColors.darkCard : AppColors.lightCard),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: finance.selectedDateRange != null
                                ? AppColors.primary
                                : (isDark ? Colors.white12 : AppColors.borderLight),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.date_range_rounded, size: 17, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                finance.selectedDateRange != null
                                    ? '${AppDateFormat.formatShort(finance.selectedDateRange!.start)} - ${AppDateFormat.formatShort(finance.selectedDateRange!.end)}'
                                    : 'Filter Rentang Tanggal',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: finance.selectedDateRange != null ? FontWeight.w600 : FontWeight.normal,
                                  color: isDark ? Colors.white70 : AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (finance.selectedDateRange != null)
                              GestureDetector(
                                onTap: () => finance.setDateRangeFilter(null),
                                child: const Icon(Icons.close_rounded, size: 16, color: AppColors.textSecondary),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Filtered totals summary bar
              Container(
                color: isDark ? AppColors.darkCard.withOpacity(0.7) : AppColors.primarySoft,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${transactions.length} Transaksi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.primaryDark,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '+${CurrencyFormat.formatCompact(filteredTotalIncome)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.income,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '-${CurrencyFormat.formatCompact(filteredTotalExpense)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.expense,
                          ),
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
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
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
            icon: const Icon(Icons.add_rounded),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
      selectedColor: isDark ? color.withOpacity(0.24) : AppColors.primaryLight,
      checkmarkColor: color,
      side: BorderSide(
        color: selected ? color : (isDark ? Colors.white12 : AppColors.borderLight),
      ),
      labelStyle: TextStyle(
        color: selected
            ? (isDark ? Colors.white : color)
            : (isDark ? Colors.white70 : AppColors.textSecondary),
        fontWeight: selected ? FontWeight.bold : FontWeight.w500,
        fontSize: 12,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
