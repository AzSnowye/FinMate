import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../widgets/custom_text_field.dart';
import '../transactions/manage_categories_screen.dart';
import 'reminders_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _editProfileName(BuildContext context, SettingsProvider settings) {
    final controller = TextEditingController(text: settings.userName);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Nama Profil'),
        content: CustomTextField(
          controller: controller,
          label: 'Nama Pengguna',
          prefixIcon: Icons.person,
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
                settings.setUserName(name);
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _editInitialBalance(BuildContext context, SettingsProvider settings) {
    final controller = TextEditingController(
      text: CurrencyFormat.formatRupiah(settings.initialBalance, showSymbol: false),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Atur Saldo Awal'),
        content: CustomTextField(
          controller: controller,
          label: 'Saldo Awal (Rp)',
          prefixIcon: Icons.account_balance_wallet,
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
              settings.setInitialBalance(bal);
              Navigator.of(ctx).pop();
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer2<FinanceProvider, SettingsProvider>(
      builder: (context, finance, settings, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Profil & Pengaturan', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // User profile header card
              Card(
                elevation: 0,
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: isDark ? Colors.white10 : Colors.black12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primary.withOpacity(0.2),
                        child: const Icon(Icons.person, size: 32, color: AppColors.primary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              settings.userName,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'FinMate • Manajemen Keuangan',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () => _editProfileName(context, settings),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              const Text('Pengaturan Umum', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.account_balance_wallet, color: AppColors.primary),
                      title: const Text('Saldo Awal'),
                      subtitle: Text(CurrencyFormat.formatRupiah(settings.initialBalance)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _editInitialBalance(context, settings),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.dark_mode, color: AppColors.primary),
                      title: const Text('Tema Tampilan'),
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
                      leading: const Icon(Icons.category, color: AppColors.primary),
                      title: const Text('Kelola Kategori'),
                      subtitle: const Text('Tambah, edit, atau hapus kategori'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ManageCategoriesScreen()),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.notifications, color: AppColors.primary),
                      title: const Text('Pengingat & Notifikasi'),
                      subtitle: const Text('Atur jadwal pengingat keuangan'),
                      trailing: const Icon(Icons.chevron_right),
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

              const Text('Data & Demo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.dataset_linked, color: AppColors.accent),
                      title: const Text('Isi Data Contoh Demo'),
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
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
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
                              const SnackBar(content: Text('Data demo berhasil dimuat!')),
                            );
                          }
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.delete_forever, color: AppColors.danger),
                      title: const Text('Hapus Seluruh Data', style: TextStyle(color: AppColors.danger)),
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
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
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
            ],
          ),
        );
      },
    );
  }
}
