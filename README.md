# FinMate — Aplikasi Manajemen Keuangan Pribadi

**FinMate** adalah aplikasi manajemen keuangan pribadi berbasis **Flutter (Material 3)** untuk mencatat pemasukan dan pengeluaran harian, memantau batas anggaran, mengelola target tabungan, serta menganalisis arus kas melalui grafik interaktif dan ekspor laporan CSV. Seluruh data tersimpan secara lokal menggunakan **SQLite** dan **SharedPreferences** sehingga tetap dapat digunakan secara offline.

> Tugas Project Mobile Programming • Versi `1.0.0+1` • Package `manajemntuang`

---

## Tampilan Antarmuka (UI Preview)

<table>
  <tr>
    <td align="center" width="33%">
      <b>1. Dashboard (Home)</b><br/>
      <sub>Ringkasan saldo, aksi cepat, grafik & transaksi terbaru</sub>
    </td>
    <td align="center" width="33%">
      <b>2. Riwayat Transaksi</b><br/>
      <sub>Pencarian, filter tipe, rentang tanggal & kelola kategori</sub>
    </td>
    <td align="center" width="33%">
      <b>3. Anggaran Bulanan</b><br/>
      <sub>Progress pemakaian budget & peringatan batas</sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/screenshots/1_dashboard.png" alt="Dashboard FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/2_transactions.png" alt="Riwayat Transaksi FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/3_budgets.png" alt="Anggaran Bulanan FinMate" width="240"/>
    </td>
  </tr>
  <tr>
    <td align="center">
      <b>4. Target Tabungan</b><br/>
      <sub>Progres tabungan, setor uang & tarik dana</sub>
    </td>
    <td align="center">
      <b>5. Analisis & Laporan</b><br/>
      <sub>Surplus/defisit, pie chart, bar chart 7 hari & ekspor CSV</sub>
    </td>
    <td align="center">
      <b>6. Profil & Pengaturan (Dark Mode)</b><br/>
      <sub>Saldo awal, tema terang/gelap, pengingat & data demo</sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/screenshots/4_savings.png" alt="Target Tabungan FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/5_statistics.png" alt="Statistik FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/6_settings_dark.png" alt="Pengaturan Dark Mode FinMate" width="240"/>
    </td>
  </tr>
</table>

---

## Fitur Utama

- **Dashboard Ringkas**
  - Kartu **Total Saldo Utama** yang menghitung otomatis saldo awal, total pemasukan, total pengeluaran, serta setoran/penarikan tabungan.
  - Tombol **Aksi Cepat** untuk menambah Pemasukan, Pengeluaran, atau Target Tabungan.
  - Grafik donat pengeluaran bulan ini dan daftar 5 transaksi terbaru.
- **Manajemen Transaksi & Kategori**
  - Tambah, edit, dan hapus transaksi (dengan konfirmasi *swipe-to-delete*).
  - Pencarian berdasarkan judul, kategori, atau catatan serta filter tipe transaksi (`Semua`, `Pemasukan`, `Pengeluaran`, `Tabungan`) dan rentang tanggal.
  - Kelola kategori kustom (nama, tipe pemasukan/pengeluaran, pilihan ikon, dan warna).
- **Anggaran & Target Tabungan**
  - Buat anggaran per kategori dengan periode harian, mingguan, atau bulanan.
  - Indikator status otomatis: **Hampir Batas!** (≥ 80%) dan **Melebihi!** (≥ 100%).
  - Buat target tabungan lengkap dengan tanggal target, fitur **Setor Uang** dan **Tarik Dana** yang otomatis tercatat di riwayat transaksi.
- **Statistik & Ekspor CSV**
  - Ringkasan Pemasukan, Pengeluaran, status **Surplus/Defisit**, dan kategori pengeluaran terbesar.
  - Visualisasi **Pie Chart** distribusi pengeluaran kategori dan **Bar Chart** perbandingan 7 hari terakhir menggunakan `fl_chart`.
  - **Ekspor Laporan CSV** ke direktori dokumen perangkat.
- **Personalisasi, Pengingat & Data Demo**
  - Dukungan tema **Terang**, **Gelap**, atau **Mengikuti Sistem**.
  - Pengaturan nama pengguna, saldo awal, dan daftar pengingat pencatatan keuangan rutin.
  - Fitur **Isi Data Contoh Demo** untuk mencoba aplikasi secara instan dan **Hapus Seluruh Data** untuk reset.

---

## Teknologi & Paket yang Digunakan

| Kategori | Paket / Teknologi | Versi |
|---|---|---|
| Framework | Flutter (Material 3) & Dart SDK | `^3.0.0` |
| State Management | `provider` | `^6.1.2` |
| Database Lokal | `sqflite` & `path` | `^2.3.3+1` / `^1.9.0` |
| Grafik & Visualisasi | `fl_chart` | `^0.69.0` |
| Lokalisasi & Format | `intl` & `flutter_localizations` (`id_ID`, `en_US`) | `^0.20.2` |
| Preferensi Lokal | `shared_preferences` | `^2.3.2` |
| Ekspor Laporan | `csv` & `path_provider` | `^6.0.0` / `^2.1.4` |

---

## Struktur Proyek

```text
lib/
├── main.dart                                  # Entry point & inisialisasi locale id_ID
├── app.dart                                   # Konfigurasi MaterialApp, tema light/dark & Provider
├── database/
│   └── database_helper.dart                   # SQLite helper (6 tabel, seed kategori, pengingat & demo)
├── models/
│   ├── budget_model.dart
│   ├── category_model.dart
│   ├── reminder_model.dart
│   ├── savings_goal_model.dart
│   ├── savings_transaction_model.dart
│   └── transaction_model.dart
├── providers/
│   ├── finance_provider.dart                  # State transaksi, anggaran, tabungan, kategori & filter
│   └── settings_provider.dart                 # State tema, nama pengguna, saldo awal & notifikasi
├── screens/
│   ├── main_navigation_screen.dart            # Bottom NavigationBar 5 tab utama
│   ├── dashboard/
│   │   └── dashboard_screen.dart
│   ├── transactions/
│   │   ├── transactions_screen.dart
│   │   ├── add_edit_transaction_dialog.dart
│   │   └── manage_categories_screen.dart
│   ├── budgets/
│   │   ├── budgets_screen.dart
│   │   └── add_edit_budget_dialog.dart
│   ├── savings/
│   │   ├── add_edit_savings_dialog.dart
│   │   └── deposit_withdraw_savings_dialog.dart
│   ├── statistics/
│   │   └── statistics_screen.dart
│   └── settings/
│       ├── settings_screen.dart
│       └── reminders_screen.dart
├── utils/
│   ├── constants.dart                           # Palet warna (Emerald & Dark Slate), ikon & warna kategori
│   ├── currency_format.dart                   # Formatter Rupiah (Rp) & angka ringkas (jt / rb / M)
│   └── date_format.dart                       # Formatter tanggal & waktu lokal Indonesia
└── widgets/
    ├── budget_progress_card.dart
    ├── custom_text_field.dart
    ├── empty_state.dart
    ├── quick_action_button.dart
    ├── savings_card.dart
    ├── summary_card.dart
    └── transaction_item.dart
```

### Skema Database SQLite (`financial_management.db`)
- `categories` — Kategori pemasukan dan pengeluaran (default & kustom)
- `transactions` — Catatan pemasukan, pengeluaran, setoran tabungan, dan penarikan tabungan
- `budgets` — Batas anggaran per kategori beserta periode (`daily`, `weekly`, `monthly`)
- `savings_goals` — Daftar target tabungan dan akumulasi dana saat ini
- `savings_transactions` — Riwayat setoran (`deposit`) dan penarikan (`withdraw`) tabungan
- `reminders` — Daftar pengingat pencatatan keuangan rutin

---

## Cara Menjalankan Proyek

1. **Pastikan Flutter SDK sudah terpasang** (Dart SDK `^3.0.0`).
2. **Clone atau buka direktori proyek**, lalu unduh dependensi:
   ```bash
   flutter pub get
   ```
3. **Jalankan aplikasi** pada emulator atau perangkat Android/target yang tersedia:
   ```bash
   flutter run
   ```
4. *(Opsional)* Buka tab **Profil → Isi Data Contoh Demo** di dalam aplikasi untuk langsung melihat simulasi transaksi, anggaran, tabungan, dan grafik statistik.
