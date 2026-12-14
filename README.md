# FinMate — Aplikasi Manajemen Keuangan Pribadi

**FinMate** adalah aplikasi manajemen keuangan pribadi berbasis **Flutter (Material 3)** untuk mencatat pemasukan dan pengeluaran harian, memantau batas anggaran, mengelola target tabungan, serta menganalisis arus kas melalui grafik interaktif dan ekspor laporan CSV. Aplikasi ini mendukung **autentikasi multi-pengguna (Login, Registrasi, & Logout)** dengan isolasi data per akun menggunakan database lokal **SQLite** dan **SharedPreferences**.

> Tugas Project Mobile Programming • Versi `1.0.0+1` • Package `manajemntuang`

---

## Tampilan Antarmuka (UI Preview)

<table>
  <tr>
    <td align="center" width="33%">
      <b>1. Login Pengguna</b><br/>
      <sub>Autentikasi akun SQLite, akun demo & registrasi</sub>
    </td>
    <td align="center" width="33%">
      <b>2. Dashboard (Home)</b><br/>
      <sub>Ringkasan saldo, aksi cepat, grafik & transaksi terbaru</sub>
    </td>
    <td align="center" width="33%">
      <b>3. Riwayat Transaksi</b><br/>
      <sub>Pencarian, filter tipe, rentang tanggal & kelola kategori</sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/screenshots/0_login.png" alt="Login FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/1_dashboard.png" alt="Dashboard FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/2_transactions.png" alt="Riwayat Transaksi FinMate" width="240"/>
    </td>
  </tr>
  <tr>
    <td align="center">
      <b>4. Anggaran Bulanan</b><br/>
      <sub>Progress pemakaian budget & peringatan batas</sub>
    </td>
    <td align="center">
      <b>5. Target Tabungan</b><br/>
      <sub>Progres tabungan, setor uang & tarik dana</sub>
    </td>
    <td align="center">
      <b>6. Analisis & Laporan</b><br/>
      <sub>Surplus/defisit, pie chart, bar chart 7 hari & ekspor CSV</sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/screenshots/3_budgets.png" alt="Anggaran Bulanan FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/4_savings.png" alt="Target Tabungan FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/5_statistics.png" alt="Statistik FinMate" width="240"/>
    </td>
  </tr>
  <tr>
    <td align="center" colspan="3">
      <b>7. Profil & Pengaturan (Dark Mode)</b><br/>
      <sub>Saldo awal, tema terang/gelap, pengingat, data demo & keluar akun</sub><br/><br/>
      <img src="docs/screenshots/6_settings_dark.png" alt="Pengaturan Dark Mode FinMate" width="240"/>
    </td>
  </tr>
</table>

---

## Fitur Utama

- **Autentikasi Pengguna & Multi-Akun (Database SQLite)**
  - Halaman **Login** dan **Registrasi Akun Baru** (nama lengkap, email unik, saldo awal opsional, dan konfirmasi kata sandi).
  - Kata sandi di-hash menggunakan **SHA-256 teriterasi dengan salt acak per pengguna** (`PasswordHasher`).
  - Persistensi sesi login via `SharedPreferences` dan tombol **Keluar Akun** pada menu Profil.
  - Setiap pengguna memiliki data transaksi, kategori, anggaran, target tabungan, dan pengingat yang terisolasi berdasarkan `user_id`.
  - Tersedia akun demo bawaan (`demo@finmate.app` / `123456`) yang dapat diisi cepat dari layar Login.
- **Dashboard Ringkas**
  - Kartu **Total Saldo Utama** yang menghitung otomatis saldo awal akun, total pemasukan, total pengeluaran, serta setoran/penarikan tabungan.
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
  - Pengaturan nama profil, saldo awal (tersimpan di tabel `users`), dan daftar pengingat pencatatan keuangan rutin.
  - Fitur **Isi Data Contoh Demo** dan **Hapus Seluruh Data** per akun pengguna.

---

## Teknologi & Paket yang Digunakan

| Kategori | Paket / Teknologi | Versi |
|---|---|---|
| Framework | Flutter (Material 3) & Dart SDK | `^3.0.0` |
| State Management | `provider` (`ChangeNotifierProxyProvider`) | `^6.1.2` |
| Database Lokal | `sqflite` & `path` | `^2.3.3+1` / `^1.9.0` |
| Grafik & Visualisasi | `fl_chart` | `^0.69.0` |
| Lokalisasi & Format | `intl` & `flutter_localizations` (`id_ID`, `en_US`) | `^0.20.2` |
| Preferensi & Sesi | `shared_preferences` | `^2.3.2` |
| Ekspor Laporan | `csv` & `path_provider` | `^6.0.0` / `^2.1.4` |

---

## Struktur Proyek

```text
lib/
├── main.dart                                  # Entry point & inisialisasi locale id_ID
├── app.dart                                   # MaterialApp, AuthGate, ProxyProvider & tema light/dark
├── database/
│   └── database_helper.dart                   # SQLite v2 (7 tabel, migrasi v1->v2, auth & CRUD per user_id)
├── models/
│   ├── user_model.dart                        # Model akun pengguna (id, name, email, hash, salt, initialBalance)
│   ├── budget_model.dart
│   ├── category_model.dart
│   ├── reminder_model.dart
│   ├── savings_goal_model.dart
│   ├── savings_transaction_model.dart
│   └── transaction_model.dart
├── providers/
│   ├── auth_provider.dart                     # Login, register, logout, update profil & restore session
│   ├── finance_provider.dart                  # State transaksi, anggaran, tabungan, kategori per user_id
│   └── settings_provider.dart                 # State tema & notifikasi utama
├── screens/
│   ├── main_navigation_screen.dart            # Bottom NavigationBar 5 tab utama
│   ├── auth/
│   │   ├── login_screen.dart                  # Layar login & pengisian cepat akun demo
│   │   └── register_screen.dart               # Layar pendaftaran akun baru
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
│   ├── constants.dart                           # Palet warna, ikon & warna kategori
│   ├── currency_format.dart                   # Formatter Rupiah (Rp) & angka ringkas (jt / rb / M)
│   ├── date_format.dart                       # Formatter tanggal & waktu lokal Indonesia
│   └── password_hasher.dart                   # Pure-Dart SHA-256 + salt acak untuk kata sandi
└── widgets/
    ├── budget_progress_card.dart
    ├── custom_text_field.dart
    ├── empty_state.dart
    ├── quick_action_button.dart
    ├── savings_card.dart
    ├── summary_card.dart
    └── transaction_item.dart
```

### Skema Database SQLite (`financial_management.db` v2)
- `users` — Akun pengguna (`id`, `name`, `email`, `password_hash`, `salt`, `initial_balance`, `created_at`)
- `categories` — Kategori pemasukan & pengeluaran milik pengguna (`user_id` FK)
- `transactions` — Catatan pemasukan, pengeluaran, setoran tabungan, & penarikan tabungan (`user_id` FK, `category_id` FK nullable)
- `budgets` — Batas anggaran per kategori (`user_id` FK, `category_id` FK)
- `savings_goals` — Daftar target tabungan (`user_id` FK)
- `savings_transactions` — Riwayat setor & tarik tabungan (`user_id` FK, `savings_goal_id` FK)
- `reminders` — Daftar pengingat rutin milik pengguna (`user_id` FK)

### Dokumentasi Diagram (`docs/diagrams/`)
- [Use Case Diagram](docs/diagrams/use_case_diagram.png)
- [Activity Diagram](docs/diagrams/activity_diagram.png)
- [Entity Relationship Diagram (ERD)](docs/diagrams/erd_diagram.png)
- [Logical Record Structure (LRS)](docs/diagrams/lrs_diagram.png)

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
4. **Masuk ke aplikasi** menggunakan akun demo (`demo@finmate.app` / `123456`) atau klik **Daftar Sekarang** untuk membuat akun baru, lalu buka **Profil → Isi Data Contoh Demo** jika ingin mengisi contoh transaksi.
