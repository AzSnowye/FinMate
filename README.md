# FinMate — Aplikasi Manajemen Keuangan Pribadi

**FinMate** adalah aplikasi manajemen keuangan pribadi berbasis **Flutter (Material 3)** dengan **Modern Green Fintech Theme** yang dirancang sederhana dan fokus pada 5 fitur inti: **Transaksi**, **Rekening**, **Rekap**, **Hutang**, dan **Profil**. Aplikasi ini dilengkapi **Onboarding Slide** saat pertama kali dibuka, autentikasi multi-pengguna (**Masuk Akun, Daftar Akun Baru, & Keluar Akun**), penyimpanan lokal **SQLite** (`version: 6`), serta **SharedPreferences**.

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
      <b>2. Transaksi</b><br/>
      <sub>Catat pemasukan/pengeluaran, filter rekening & tanggal</sub>
    </td>
    <td align="center" width="33%">
      <b>3. Rekening</b><br/>
      <sub>Kelola Tunai, Bank, E-Wallet & total saldo gabungan</sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/screenshots/0_login.png" alt="Login FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/1_transaksi.png" alt="Transaksi FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/2_rekening.png" alt="Rekening FinMate" width="240"/>
    </td>
  </tr>
  <tr>
    <td align="center">
      <b>4. Rekap Keuangan</b><br/>
      <sub>Saldo total, surplus/defisit, grafik pie/bar & ekspor CSV</sub>
    </td>
    <td align="center">
      <b>5. Hutang & Piutang</b><br/>
      <sub>Catat hutang/piutang, cicilan & status lunas</sub>
    </td>
    <td align="center">
      <b>6. Profil & Pengaturan</b><br/>
      <sub>Profil akun, desimal, kategori, demo & keluar akun</sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/screenshots/3_rekap.png" alt="Rekap FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/4_hutang.png" alt="Hutang FinMate" width="240"/>
    </td>
    <td align="center">
      <img src="docs/screenshots/5_profil_dark.png" alt="Profil FinMate" width="240"/>
    </td>
  </tr>
</table>

---

## Fitur Utama

- **Onboarding & Autentikasi Pengguna (`users`)**
  - **Onboarding Slide** muncul sekali saat aplikasi pertama kali dibuka untuk menjelaskan fungsi dan manfaat FinMate.
  - Halaman **Masuk Akun** (dilengkapi pilihan **Akun Tersimpan**) dan **Daftar Akun Baru** (nama lengkap, email unik, saldo awal UANG TUNAI opsional, dan konfirmasi kata sandi).
  - Kata sandi di-hash menggunakan **SHA-256 teriterasi dengan salt acak per pengguna** (`PasswordHasher`).
  - Sesi login tersimpan via `SharedPreferences` dan setiap data terisolasi per `user_id`.
  - Tersedia akun demo bawaan (`demo@finmate.app` / `123456`) lewat tombol **Isi Demo**.
- **1. Transaksi**
  - Tambah, edit, dan hapus (*swipe-to-delete*) transaksi pemasukan maupun pengeluaran yang terhubung langsung ke **Rekening** dan **Kategori**, dilengkapi input angka koma otomatis (`1,000,000`).
  - Pencarian cepat serta filter tipe (`Semua`, `Pemasukan`, `Pengeluaran`), filter per rekening, dan rentang tanggal.
  - Kelola kategori kustom (ikon, warna, tipe pemasukan/pengeluaran).
- **2. Rekening**
  - Tersedia 9 rekening bawaan (**BCA**, **BRI**, **DANA**, **GOPAY**, **JAGO**, **JENIUS**, **MANDIRI**, **OVO**, **UANG TUNAI**) beserta pilihan cepat saat menambah rekening baru.
  - Setiap transaksi pemasukan/pengeluaran otomatis menambah atau mengurangi saldo rekening terkait.
- **3. Rekap**
  - Ringkasan saldo seluruh rekening, total pemasukan, total pengeluaran, status **Surplus/Defisit**, sisa hutang/piutang, dan pengeluaran terbesar.
  - Filter periode (`Harian`, `Mingguan`, `Bulanan`, `Semua`), **Pie Chart** distribusi kategori, **Bar Chart** 7 hari terakhir (`fl_chart`), serta **Ekspor Laporan CSV**.
- **4. Hutang**
  - Catat **Hutang Saya** (*payable*) maupun **Piutang** (*receivable*) lengkap dengan nama pihak, nominal, jatuh tempo, dan progres pembayaran.
  - Fitur **Bayar / Cicil Hutang** dan **Catat Pembayaran Masuk** yang opsional otomatis tercatat ke riwayat transaksi dan memperbarui saldo rekening.
- **5. Profil**
  - Ubah nama profil, toggle **Tampilkan Angka Desimal**, akses **Kelola Kategori**, **Isi Data Contoh Demo**, **Hapus Seluruh Data**, **Masuk Akun Lain**, dan **Keluar Akun**.

---

## Teknologi & Paket yang Digunakan

| Kategori | Paket / Teknologi | Versi |
|---|---|---|
| Framework | Flutter (Material 3) & Dart SDK | `^3.0.0` |
| State Management | `provider` (`ChangeNotifierProxyProvider`) | `^6.1.2` |
| Database Lokal | `sqflite` & `path` | `^2.3.3+1` / `^1.9.0` |
| Grafik & Visualisasi | `fl_chart` | `^0.69.0` |
| Lokalisasi & Format | `intl` & `flutter_localizations` (`id_ID`) | `^0.20.2` |
| Preferensi & Sesi | `shared_preferences` | `^2.3.2` |
| Ekspor Laporan | `csv` & `path_provider` | `^6.0.0` / `^2.1.4` |

---

## Struktur Proyek

```text
lib/
├── main.dart                                  # Entry point & inisialisasi locale id_ID
├── app.dart                                   # MaterialApp, AuthGate, ProxyProvider & tema Emerald Green
├── database/
│   └── database_helper.dart                   # SQLite v6 (5 tabel: users, accounts, categories, transactions, debts)
├── models/
│   ├── account_model.dart                     # Model rekening (Tunai, Bank, E-Wallet)
│   ├── category_model.dart                    # Model kategori transaksi
│   ├── debt_model.dart                        # Model hutang & piutang
│   ├── transaction_model.dart                 # Model transaksi (terhubung ke category_id & account_id)
│   └── user_model.dart                        # Model pengguna (id, name, email, hash, salt)
├── providers/
│   ├── auth_provider.dart                     # Login, register, logout, update profil & restore session
│   ├── finance_provider.dart                  # State transaksi, rekening, rekap, hutang & kategori per user_id
│   └── settings_provider.dart                 # State onboarding pertama kali & tampilkan angka desimal
├── screens/
│   ├── main_navigation_screen.dart            # Bottom NavigationBar 5 tab: Transaksi, Rekening, Rekap, Hutang, Profil
│   ├── onboarding/
│   │   └── onboarding_screen.dart             # Slide pengenalan fungsi & manfaat saat pertama buka aplikasi
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── transactions/
│   │   ├── transactions_screen.dart
│   │   ├── add_edit_transaction_dialog.dart
│   │   └── manage_categories_screen.dart
│   ├── accounts/
│   │   ├── accounts_screen.dart
│   │   └── add_edit_account_dialog.dart
│   ├── recap/
│   │   └── recap_screen.dart
│   ├── debts/
│   │   ├── debts_screen.dart
│   │   ├── add_edit_debt_dialog.dart
│   │   └── pay_debt_dialog.dart
│   └── settings/
│       └── settings_screen.dart
├── utils/
│   ├── constants.dart                           # Modern Green Fintech Theme (#10B981, #047857, #D1FAE5, #F8FAFC)
│   ├── currency_format.dart
│   ├── date_format.dart
│   └── password_hasher.dart                   # Pure-Dart SHA-256 + salt acak
└── widgets/
    ├── custom_text_field.dart
    ├── empty_state.dart
    └── transaction_item.dart
```

### Skema Database SQLite (`financial_management.db` v6)
- `users` — Akun pengguna (`id`, `name`, `email`, `password_hash`, `salt`, `created_at`)
- `accounts` — Daftar rekening/dompet milik pengguna (`user_id` FK)
- `categories` — Kategori pemasukan & pengeluaran milik pengguna (`user_id` FK)
- `transactions` — Catatan pemasukan & pengeluaran (`user_id` FK, `category_id` FK, `account_id` FK)
- `debts` — Catatan hutang & piutang milik pengguna (`user_id` FK)

### Dokumentasi Diagram (`docs/diagrams/`)
- [Use Case Diagram](docs/diagrams/use_case_diagram.png)
- [Activity Diagram](docs/diagrams/activity_diagram.png)
- [Entity Relationship Diagram (ERD)](docs/diagrams/erd_diagram.png)
- [Logical Record Structure (LRS)](docs/diagrams/lrs_diagram.png)

---

## Cara Menjalankan Proyek

1. **Pastikan Flutter SDK sudah terpasang** (Dart SDK `^3.0.0`).
2. **Unduh dependensi dan jalankan aplikasi**:
   ```bash
   flutter pub get
   flutter run
   ```
3. **Masuk ke aplikasi** menggunakan akun demo (`demo@finmate.app` / `123456`) atau klik **Daftar Sekarang** untuk membuat akun baru, lalu buka **Profil → Isi Data Contoh Demo** untuk mengisi contoh transaksi, rekening, dan hutang.
