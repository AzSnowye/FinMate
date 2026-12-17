import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/account_model.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../widgets/empty_state.dart';
import 'add_edit_account_dialog.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  String _typeLabel(String type) {
    if (type == 'cash') return 'Tunai / Cash';
    if (type == 'ewallet') return 'Dompet Digital';
    return 'Rekening Bank';
  }

  Future<void> _confirmDelete(BuildContext context, FinanceProvider finance, AccountModel acc) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Rekening'),
        content: Text('Yakin ingin menghapus rekening "${acc.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && acc.id != null) {
      await finance.deleteAccount(acc.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer2<FinanceProvider, SettingsProvider>(
      builder: (context, finance, settings, child) {
        final accounts = finance.accounts;
        final totalBalance = finance.getTotalAccountsBalance();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Rekening', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => finance.loadAllData(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
              children: [
                // Total Balance Hero Card
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryDark.withOpacity(0.28),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -28,
                        right: -24,
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Saldo Semua Rekening',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${accounts.length} Rekening',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              CurrencyFormat.formatRupiah(totalBalance),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  'Daftar Rekening & Dompet',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                if (accounts.isEmpty)
                  EmptyState(
                    title: 'Belum Ada Rekening',
                    message: 'Tambahkan rekening bank, tunai, atau e-wallet untuk melacak saldomu.',
                    icon: Icons.account_balance_outlined,
                    buttonText: 'Tambah Rekening',
                    onButtonPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => const AddEditAccountDialog(),
                      );
                    },
                  )
                else
                  ...accounts.map((acc) {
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
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        leading: Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.primary.withOpacity(0.18) : AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            AppIcons.fromCodePoint(
                              acc.iconCode,
                              fallback: Icons.account_balance_rounded,
                            ),
                            color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                            size: 22,
                          ),
                        ),
                        title: Text(
                          acc.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          _typeLabel(acc.type),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white54 : AppColors.textSecondary,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              CurrencyFormat.formatRupiah(acc.balance),
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: acc.balance >= 0 ? AppColors.income : AppColors.expense,
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert_rounded, size: 20),
                              onSelected: (val) {
                                if (val == 'edit') {
                                  showDialog(
                                    context: context,
                                    builder: (ctx) => AddEditAccountDialog(account: acc),
                                  );
                                } else if (val == 'delete') {
                                  _confirmDelete(context, finance, acc);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'edit', child: Text('Edit Rekening')),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Hapus', style: TextStyle(color: AppColors.expense)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AddEditAccountDialog(account: acc),
                          );
                        },
                      ),
                    );
                  }),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => const AddEditAccountDialog(),
              );
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah Rekening', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }
}
