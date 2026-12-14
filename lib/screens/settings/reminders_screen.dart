import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/constants.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<FinanceProvider, SettingsProvider>(
      builder: (context, finance, settings, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Pengingat & Notifikasi', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: SwitchListTile(
                  activeTrackColor: AppColors.primary,
                  title: const Text('Aktifkan Notifikasi Utama', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Menerima pengingat pencatatan keuangan harian'),
                  value: settings.notificationsEnabled,
                  onChanged: (val) {
                    settings.setNotificationsEnabled(val);
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text('Daftar Pengingat Rutin', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              if (!settings.notificationsEnabled)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Notifikasi utama nonaktif. Aktifkan sakelar di atas untuk mengaktifkan pengingat.',
                    style: TextStyle(fontSize: 12, color: AppColors.warning),
                  ),
                ),
              const SizedBox(height: 8),
              ...finance.reminders.map((r) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.alarm_rounded, color: AppColors.primaryDark, size: 20),
                    ),
                    title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('Pukul ${r.time} • Frekuensi: ${r.frequency == "daily" ? "Setiap Hari" : "Mingguan"}'),
                    trailing: Switch(
                      activeTrackColor: AppColors.primary,
                      value: r.isEnabled && settings.notificationsEnabled,
                      onChanged: settings.notificationsEnabled
                          ? (val) {
                              finance.toggleReminder(r);
                            }
                          : null,
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
