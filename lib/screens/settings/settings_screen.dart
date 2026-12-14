import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../widgets/custom_text_field.dart';
import '../transactions/manage_categories_screen.dart';
import 'reminders_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _editProfileName(BuildContext context, AuthProvider auth) {
    final controller = TextEditingController(text: auth.currentUser?.name ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Nama Profil'),
        content: CustomTextField(
          controller: controller,
          label: 'Nama Pengguna',
          prefixIcon: Icons.person_outline_rounded,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                auth.updateUserName(name);
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _editInitialBalance(BuildContext context, AuthProvider auth) {
    final controller = TextEditingController(
      text: CurrencyFormat.formatRupiah(auth.currentUser?.initialBalance ?? 0.0, showSymbol: false),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Atur Saldo Awal'),
        content: CustomTextField(
          controller: controller,
          label: 'Saldo Awal (Rp)',
          prefixIcon: Icons.account_balance_wallet_outlined,
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              final bal = CurrencyFormat.parseDouble(controller.text);
              auth.updateInitialBalance(bal);
              Navigator.of(ctx).pop();
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, AuthProvider auth) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await auth.logout();
    }
  }

  Widget _leadingBadge(IconData icon, Color color, Color bg, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: isDark ? color.withOpacity(0.18) : bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _sectionCard(BuildContext context, bool isDark, Widget child) {
    return Container(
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer3<FinanceProvider, SettingsProvider, AuthProvider>(
      builder: (context, finance, settings, auth, child) {
        final user = auth.currentUser;
        final userName = user?.name ?? 'Pengguna';
        final userEmail = user?.email ?? 'FinMate • Manajemen Keuangan';
        final initialBalance = user?.initialBalance ?? 0.0;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profil & Pengaturan', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // User profile header card with Emerald accent
              Container(
                decoration: BoxDecoration(
                  gradient: isDark ? null : AppColors.primaryGradient,
                  color: isDark ? AppColors.darkCard : null,
                  borderRadius: BorderRadius.circular(22),
                  border: isDark ? Border.all(color: Colors.white12) : null,
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? Colors.black26 : AppColors.primaryDark.withOpacity(0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: isDark
                            ? AppColors.primary.withOpacity(0.2)
                            : Colors.white.withOpacity(0.22),
                        child: Icon(
                          Icons.person_rounded,
                          size: 30,
                          color: isDark ? AppColors.primaryLight : Colors.white,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              userEmail,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.white60 : Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withOpacity(0.08)
                              : Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.edit_rounded, size: 19, color: Colors.white),
                          onPressed: () => _editProfileName(context, auth),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              Text(
                'Pengaturan Umum',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              _sectionCard(
                context,
                isDark,
                Column(
                  children: [
                    ListTile(
                      leading: _leadingBadge(
                        Icons.account_balance_wallet_rounded,
                        AppColors.primaryDark,
                        AppColors.primaryLight,
                        isDark,
                      ),
                      title: const Text('Saldo Awal', style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(CurrencyFormat.formatRupiah(initialBalance)),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      onTap: () => _editInitialBalance(context, auth),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: _leadingBadge(
                        Icons.dark_mode_rounded,
                        AppColors.primaryDark,
                        AppColors.primaryLight,
                        isDark,
                      ),
                      title: const Text('Tema Tampilan', style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        settings.themeMode == ThemeMode.light
                            ? 'Mode Terang'
                            : settings.themeMode == ThemeMode.dark
                                ? 'Mode Gelap'
                                : 'Mengikuti Sistem',
                      ),
                      trailing: DropdownButton<ThemeMode>(
                        value: settings.themeMode,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: ThemeMode.system, child: Text('Sistem')),
                          DropdownMenuItem(value: ThemeMode.light, child: Text('Terang')),
                          DropdownMenuItem(value: ThemeMode.dark, child: Text('Gelap')),
                        ],
                        onChanged: (mode) {
                          if (mode != null) settings.setThemeMode(mode);
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: _leadingBadge(
                        Icons.category_rounded,
                        AppColors.primaryDark,
                        AppColors.primaryLight,
                        isDark,
                      ),
                      title: const Text('Kelola Kategori', style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: const Text('Tambah, edit, atau hapus kategori'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ManageCategoriesScreen()),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: _leadingBadge(
                        Icons.notifications_rounded,
                        AppColors.primaryDark,
                        AppColors.primaryLight,
                        isDark,
                      ),
                      title: const Text('Pengingat & Notifikasi', style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: const Text('Atur jadwal pengingat keuangan'),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const RemindersScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Data & Demo',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              _sectionCard(
                context,
                isDark,
                Column(
                  children: [
                    ListTile(
                      leading: _leadingBadge(
                        Icons.dataset_linked_rounded,
                        AppColors.primary,
                        AppColors.primarySoft,
                        isDark,
                      ),
                      title: const Text('Isi Data Contoh Demo', style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: const Text('Menambahkan transaksi, anggaran, & tabungan contoh'),
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Isi Data Demo'),
                            content: const Text(
                              'Data transaksi yang ada akan digantikan dengan data contoh demo. Lanjutkan?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text('Batal'),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('Ya, Isi Demo', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          await finance.seedDemoData();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Data demo berhasil dimuat!'),
                                backgroundColor: AppColors.primaryDark,
                              ),
                            );
                          }
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: _leadingBadge(
                        Icons.delete_forever_rounded,
                        AppColors.expense,
                        AppColors.expenseLight,
                        isDark,
                      ),
                      title: const Text(
                        'Hapus Seluruh Data',
                        style: TextStyle(color: AppColors.expense, fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Mereset semua transaksi, anggaran, dan tabungan'),
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Reset Hapus Seluruh Data'),
                            content: const Text(
                              'Apakah Anda yakin ingin menghapus SELURUH data keuangan? Tindakan ini tidak dapat dibatalkan.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text('Batal'),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('Hapus Semua', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          await finance.clearAllData();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Seluruh data berhasil dihapus!')),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Akun',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              _sectionCard(
                context,
                isDark,
                ListTile(
                  leading: _leadingBadge(
                    Icons.logout_rounded,
                    AppColors.expense,
                    AppColors.expenseLight,
                    isDark,
                  ),
                  title: const Text(
                    'Keluar Akun',
                    style: TextStyle(color: AppColors.expense, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Kembali ke halaman login'),
                  onTap: () => _confirmLogout(context, auth),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
