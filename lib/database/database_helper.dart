import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/account_model.dart';
import '../models/category_model.dart';
import '../models/debt_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../utils/password_hasher.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('financial_management.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 7,
      onConfigure: _onConfigure,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL DEFAULT 1,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0.0,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL DEFAULT 1,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL DEFAULT 1,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category_id INTEGER,
        category_name TEXT NOT NULL,
        account_id INTEGER,
        account_name TEXT NOT NULL DEFAULT 'Tunai',
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE debts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL DEFAULT 1,
        person_name TEXT NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        paid_amount REAL NOT NULL DEFAULT 0.0,
        type TEXT NOT NULL,
        due_date TEXT,
        is_paid INTEGER NOT NULL DEFAULT 0,
        note TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    final demoUserId = await _seedDefaultDemoUser(db);
    await _seedDefaultAccounts(db, demoUserId);
    await _seedDefaultCategories(db, demoUserId);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          password_hash TEXT NOT NULL,
          salt TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');

      final existingUsers = await db.query('users', limit: 1);
      if (existingUsers.isEmpty) {
        await _seedDefaultDemoUser(db);
      }

      for (final table in ['categories', 'transactions']) {
        final cols = await db.rawQuery('PRAGMA table_info($table)');
        if (!cols.any((c) => c['name'] == 'user_id')) {
          await db.execute('ALTER TABLE $table ADD COLUMN user_id INTEGER NOT NULL DEFAULT 1');
        }
      }
    }

    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS accounts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL DEFAULT 1,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          balance REAL NOT NULL DEFAULT 0.0,
          icon_code INTEGER NOT NULL,
          color_value INTEGER NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS debts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL DEFAULT 1,
          person_name TEXT NOT NULL,
          title TEXT NOT NULL,
          amount REAL NOT NULL,
          paid_amount REAL NOT NULL DEFAULT 0.0,
          type TEXT NOT NULL,
          due_date TEXT,
          is_paid INTEGER NOT NULL DEFAULT 0,
          note TEXT,
          created_at TEXT NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');

      final txCols = await db.rawQuery('PRAGMA table_info(transactions)');
      if (!txCols.any((c) => c['name'] == 'account_id')) {
        await db.execute('ALTER TABLE transactions ADD COLUMN account_id INTEGER');
      }
      if (!txCols.any((c) => c['name'] == 'account_name')) {
        await db.execute("ALTER TABLE transactions ADD COLUMN account_name TEXT NOT NULL DEFAULT 'UANG TUNAI'");
      }

      final users = await db.query('users');
      for (final u in users) {
        final uid = u['id'] as int;
        final accs = await db.query('accounts', where: 'user_id = ?', whereArgs: [uid], limit: 1);
        if (accs.isEmpty) {
          await _seedDefaultAccounts(db, uid);
        }
      }
    }

    if (oldVersion < 5) {
      await db.execute('DROP TABLE IF EXISTS reminders');
      try {
        await db.execute('ALTER TABLE users DROP COLUMN initial_balance');
      } catch (_) {
        // Older Android SQLite builds (< 3.35) do not support DROP COLUMN; column has DEFAULT 0.0.
      }
    }

    if (oldVersion < 6) {
      final users = await db.query('users');
      for (final u in users) {
        final uid = u['id'] as int;
        await _seedDefaultAccounts(db, uid, onlyMissing: true);
      }
    }

    if (oldVersion < 7) {
      // Hapus seluruh tabel lama yang sudah tidak dipakai setelah penyederhanaan aplikasi
      await db.execute('DROP TABLE IF EXISTS savings_transactions');
      await db.execute('DROP TABLE IF EXISTS savings_goals');
      await db.execute('DROP TABLE IF EXISTS budgets');
      await db.execute('DROP TABLE IF EXISTS reminders');
    }
  }

  Future<int> _seedDefaultDemoUser(DatabaseExecutor db) async {
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hashPassword('123456', salt);
    return await db.insert('users', {
      'name': 'Pengguna Demo',
      'email': 'demo@finmate.app',
      'password_hash': hash,
      'salt': salt,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static final List<Map<String, dynamic>> _presetAccounts = [
    {'name': 'BCA', 'type': 'bank', 'icon': Icons.account_balance_rounded.codePoint, 'color': 0xFF047857},
    {'name': 'BRI', 'type': 'bank', 'icon': Icons.account_balance_rounded.codePoint, 'color': 0xFF059669},
    {'name': 'DANA', 'type': 'ewallet', 'icon': Icons.account_balance_wallet_rounded.codePoint, 'color': 0xFF0D9488},
    {'name': 'GOPAY', 'type': 'ewallet', 'icon': Icons.account_balance_wallet_rounded.codePoint, 'color': 0xFF10B981},
    {'name': 'JAGO', 'type': 'bank', 'icon': Icons.account_balance_rounded.codePoint, 'color': 0xFF047857},
    {'name': 'JENIUS', 'type': 'bank', 'icon': Icons.account_balance_rounded.codePoint, 'color': 0xFF0D9488},
    {'name': 'MANDIRI', 'type': 'bank', 'icon': Icons.account_balance_rounded.codePoint, 'color': 0xFF059669},
    {'name': 'OVO', 'type': 'ewallet', 'icon': Icons.account_balance_wallet_rounded.codePoint, 'color': 0xFF16A34A},
    {'name': 'UANG TUNAI', 'type': 'cash', 'icon': Icons.payments_rounded.codePoint, 'color': 0xFF10B981},
  ];

  Future<void> _seedDefaultAccounts(
    DatabaseExecutor db,
    int userId, {
    double cashBalance = 0.0,
    bool onlyMissing = false,
  }) async {
    final existingNames = <String>{};
    if (onlyMissing) {
      final rows = await db.query(
        'accounts',
        columns: ['name'],
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      for (final row in rows) {
        existingNames.add((row['name'] as String).trim().toUpperCase());
      }
    }

    for (final preset in _presetAccounts) {
      final name = preset['name'] as String;
      if (onlyMissing && existingNames.contains(name.toUpperCase())) {
        continue;
      }
      final isCash = preset['type'] == 'cash';
      await db.insert('accounts', {
        'user_id': userId,
        'name': name,
        'type': preset['type'],
        'balance': isCash ? cashBalance : 0.0,
        'icon_code': preset['icon'],
        'color_value': preset['color'],
      });
    }
  }

  Future<void> _seedDefaultCategories(DatabaseExecutor db, int userId) async {
    final defaultIncome = [
      {'name': 'Gaji', 'icon': Icons.work.codePoint, 'color': 0xFF16A34A},
      {'name': 'Uang Jajan', 'icon': Icons.attach_money.codePoint, 'color': 0xFF10B981},
      {'name': 'Freelance', 'icon': Icons.laptop.codePoint, 'color': 0xFF047857},
      {'name': 'Bonus', 'icon': Icons.card_giftcard.codePoint, 'color': 0xFF0D9488},
      {'name': 'Pemasukan Lainnya', 'icon': Icons.savings.codePoint, 'color': 0xFF34D399},
    ];

    for (var cat in defaultIncome) {
      await db.insert('categories', {
        'user_id': userId,
        'name': cat['name'],
        'type': 'income',
        'icon_code': cat['icon'],
        'color_value': cat['color'],
        'is_default': 1,
      });
    }

    final defaultExpense = [
      {'name': 'Makanan & Minuman', 'icon': Icons.fastfood.codePoint, 'color': 0xFFEF4444},
      {'name': 'Transportasi', 'icon': Icons.directions_bus.codePoint, 'color': 0xFFF59E0B},
      {'name': 'Belanja', 'icon': Icons.shopping_bag.codePoint, 'color': 0xFF10B981},
      {'name': 'Tagihan', 'icon': Icons.receipt_long.codePoint, 'color': 0xFF047857},
      {'name': 'Hiburan', 'icon': Icons.movie.codePoint, 'color': 0xFF0D9488},
      {'name': 'Kesehatan', 'icon': Icons.local_hospital.codePoint, 'color': 0xFF34D399},
      {'name': 'Pengeluaran Lainnya', 'icon': Icons.drive_eta.codePoint, 'color': 0xFF64748B},
    ];

    for (var cat in defaultExpense) {
      await db.insert('categories', {
        'user_id': userId,
        'name': cat['name'],
        'type': 'expense',
        'icon_code': cat['icon'],
        'color_value': cat['color'],
        'is_default': 1,
      });
    }
  }

  // USER AUTH OPERATIONS
  Future<UserModel?> getUserByEmail(String email) async {
    final db = await instance.database;
    final normalized = email.trim().toLowerCase();
    final result = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await instance.database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await instance.database;
    final result = await db.query('users', orderBy: 'id ASC');
    return result.map((map) => UserModel.fromMap(map)).toList();
  }

  Future<UserModel> registerUser({
    required String name,
    required String email,
    required String password,
    double initialBalance = 0.0,
  }) async {
    final db = await instance.database;
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await getUserByEmail(normalizedEmail);
    if (existing != null) {
      throw Exception('Email sudah terdaftar. Silakan gunakan email lain atau masuk.');
    }

    final salt = PasswordHasher.generateSalt();
    final passwordHash = PasswordHasher.hashPassword(password, salt);
    final createdAt = DateTime.now();

    return await db.transaction((txn) async {
      final userId = await txn.insert('users', {
        'name': name.trim(),
        'email': normalizedEmail,
        'password_hash': passwordHash,
        'salt': salt,
        'created_at': createdAt.toIso8601String(),
      });

      await _seedDefaultAccounts(txn, userId, cashBalance: initialBalance);
      await _seedDefaultCategories(txn, userId);

      return UserModel(
        id: userId,
        name: name.trim(),
        email: normalizedEmail,
        passwordHash: passwordHash,
        salt: salt,
        createdAt: createdAt,
      );
    });
  }

  Future<UserModel?> authenticateUser({
    required String email,
    required String password,
  }) async {
    final user = await getUserByEmail(email);
    if (user == null) return null;
    final isValid = PasswordHasher.verifyPassword(password, user.salt, user.passwordHash);
    return isValid ? user : null;
  }

  Future<void> updateUserName(int userId, String name) async {
    final db = await instance.database;
    await db.update('users', {'name': name.trim()}, where: 'id = ?', whereArgs: [userId]);
  }

  // ACCOUNT (REKENING) CRUD
  Future<List<AccountModel>> getAccounts({required int userId}) async {
    final db = await instance.database;
    final result = await db.query('accounts', where: 'user_id = ?', whereArgs: [userId], orderBy: 'id ASC');
    return result.map((map) => AccountModel.fromMap(map)).toList();
  }

  Future<int> insertAccount(AccountModel account, {required int userId}) async {
    final db = await instance.database;
    return await db.insert('accounts', {...account.toMap(), 'user_id': userId});
  }

  Future<int> updateAccount(AccountModel account, {required int userId}) async {
    final db = await instance.database;
    return await db.update(
      'accounts',
      account.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [account.id, userId],
    );
  }

  Future<int> deleteAccount(int id, {required int userId}) async {
    final db = await instance.database;
    return await db.delete('accounts', where: 'id = ? AND user_id = ?', whereArgs: [id, userId]);
  }

  // CATEGORY CRUD
  Future<List<CategoryModel>> getCategories({required int userId, String? type}) async {
    final db = await instance.database;
    final whereClause = type != null ? 'user_id = ? AND type = ?' : 'user_id = ?';
    final whereArgs = type != null ? [userId, type] : [userId];

    final result = await db.query('categories', where: whereClause, whereArgs: whereArgs, orderBy: 'name ASC');
    return result.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<int> insertCategory(CategoryModel category, {required int userId}) async {
    final db = await instance.database;
    return await db.insert('categories', {...category.toMap(), 'user_id': userId});
  }

  Future<int> updateCategory(CategoryModel category, {required int userId}) async {
    final db = await instance.database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [category.id, userId],
    );
  }

  Future<int> deleteCategory(int id, {required int userId}) async {
    final db = await instance.database;
    return await db.delete('categories', where: 'id = ? AND user_id = ?', whereArgs: [id, userId]);
  }

  // TRANSACTION CRUD (automatically syncs account balance)
  Future<List<TransactionModel>> getTransactions({
    required int userId,
    String? type,
    int? categoryId,
    int? accountId,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  }) async {
    final db = await instance.database;
    List<String> whereClauses = ['user_id = ?'];
    List<dynamic> whereArgs = [userId];

    if (type != null && type != 'all') {
      whereClauses.add('type = ?');
      whereArgs.add(type);
    }

    if (categoryId != null) {
      whereClauses.add('category_id = ?');
      whereArgs.add(categoryId);
    }

    if (accountId != null) {
      whereClauses.add('account_id = ?');
      whereArgs.add(accountId);
    }

    if (startDate != null) {
      whereClauses.add('date >= ?');
      whereArgs.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      whereClauses.add('date <= ?');
      whereArgs.add(endDate.toIso8601String());
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      whereClauses.add('(title LIKE ? OR category_name LIKE ? OR account_name LIKE ? OR note LIKE ?)');
      final term = '%${searchQuery.trim()}%';
      whereArgs.addAll([term, term, term, term]);
    }

    final result = await db.query(
      'transactions',
      where: whereClauses.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'date DESC, id DESC',
    );

    return result.map((map) => TransactionModel.fromMap(map)).toList();
  }

  Future<void> _adjustAccountBalance(
    DatabaseExecutor txn, {
    required int? accountId,
    required int userId,
    required double delta,
  }) async {
    if (accountId == null || delta == 0) return;
    await txn.rawUpdate(
      'UPDATE accounts SET balance = balance + ? WHERE id = ? AND user_id = ?',
      [delta, accountId, userId],
    );
  }

  Future<int> insertTransaction(TransactionModel tx, {required int userId}) async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      final id = await txn.insert('transactions', {...tx.toMap(), 'user_id': userId});
      final delta = tx.type == 'income' ? tx.amount : -tx.amount;
      await _adjustAccountBalance(txn, accountId: tx.accountId, userId: userId, delta: delta);
      return id;
    });
  }

  Future<int> updateTransaction(TransactionModel tx, {required int userId}) async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      final oldRows = await txn.query(
        'transactions',
        where: 'id = ? AND user_id = ?',
        whereArgs: [tx.id, userId],
        limit: 1,
      );
      if (oldRows.isNotEmpty) {
        final oldTx = TransactionModel.fromMap(oldRows.first);
        final revertDelta = oldTx.type == 'income' ? -oldTx.amount : oldTx.amount;
        await _adjustAccountBalance(txn, accountId: oldTx.accountId, userId: userId, delta: revertDelta);
      }

      final count = await txn.update(
        'transactions',
        tx.toMap(),
        where: 'id = ? AND user_id = ?',
        whereArgs: [tx.id, userId],
      );

      final applyDelta = tx.type == 'income' ? tx.amount : -tx.amount;
      await _adjustAccountBalance(txn, accountId: tx.accountId, userId: userId, delta: applyDelta);
      return count;
    });
  }

  Future<int> deleteTransaction(int id, {required int userId}) async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      final oldRows = await txn.query(
        'transactions',
        where: 'id = ? AND user_id = ?',
        whereArgs: [id, userId],
        limit: 1,
      );
      if (oldRows.isNotEmpty) {
        final oldTx = TransactionModel.fromMap(oldRows.first);
        final revertDelta = oldTx.type == 'income' ? -oldTx.amount : oldTx.amount;
        await _adjustAccountBalance(txn, accountId: oldTx.accountId, userId: userId, delta: revertDelta);
      }
      return await txn.delete('transactions', where: 'id = ? AND user_id = ?', whereArgs: [id, userId]);
    });
  }

  // DEBT (HUTANG & PIUTANG) CRUD
  Future<List<DebtModel>> getDebts({required int userId}) async {
    final db = await instance.database;
    final result = await db.query(
      'debts',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'is_paid ASC, id DESC',
    );
    return result.map((map) => DebtModel.fromMap(map)).toList();
  }

  Future<int> insertDebt(DebtModel debt, {required int userId}) async {
    final db = await instance.database;
    return await db.insert('debts', {...debt.toMap(), 'user_id': userId});
  }

  Future<int> updateDebt(DebtModel debt, {required int userId}) async {
    final db = await instance.database;
    return await db.update(
      'debts',
      debt.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [debt.id, userId],
    );
  }

  Future<int> deleteDebt(int id, {required int userId}) async {
    final db = await instance.database;
    return await db.delete('debts', where: 'id = ? AND user_id = ?', whereArgs: [id, userId]);
  }

  // DEMO DATA SEEDING (per user)
  Future<void> seedDemoData({required int userId}) async {
    final db = await instance.database;

    await db.delete('transactions', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('accounts', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('debts', where: 'user_id = ?', whereArgs: [userId]);

    var categories = await getCategories(userId: userId);
    if (categories.isEmpty) {
      await _seedDefaultCategories(db, userId);
      categories = await getCategories(userId: userId);
    }

    int? getCatId(String name) {
      final found = categories.where((c) => c.name.toLowerCase() == name.toLowerCase()).toList();
      return found.isNotEmpty ? found.first.id : null;
    }

    // Seed all 9 accounts with sample initial balances
    final sampleBalances = <String, double>{
      'BCA': 2000000,
      'BRI': 750000,
      'DANA': 250000,
      'GOPAY': 500000,
      'JAGO': 1000000,
      'JENIUS': 500000,
      'MANDIRI': 1500000,
      'OVO': 200000,
      'UANG TUNAI': 500000,
    };
    final accountIds = <String, int>{};
    for (final preset in _presetAccounts) {
      final name = preset['name'] as String;
      final id = await insertAccount(
        AccountModel(
          name: name,
          type: preset['type'] as String,
          balance: sampleBalances[name] ?? 0.0,
          iconCode: preset['icon'] as int,
          colorValue: preset['color'] as int,
        ),
        userId: userId,
      );
      accountIds[name] = id;
    }

    final cashId = accountIds['UANG TUNAI']!;
    final bankId = accountIds['BCA']!;
    final walletId = accountIds['GOPAY']!;

    final now = DateTime.now();
    final currentMonthStart = DateTime(now.year, now.month, 1);

    final demoTransactions = [
      TransactionModel(
        title: 'Gaji Bulanan',
        amount: 5000000,
        type: 'income',
        categoryId: getCatId('Gaji'),
        categoryName: 'Gaji',
        accountId: bankId,
        accountName: 'BCA',
        date: currentMonthStart.add(const Duration(days: 1)),
        note: 'Transfer gaji bulan ini',
      ),
      TransactionModel(
        title: 'Project Website Freelance',
        amount: 1500000,
        type: 'income',
        categoryId: getCatId('Freelance'),
        categoryName: 'Freelance',
        accountId: bankId,
        accountName: 'BCA',
        date: currentMonthStart.add(const Duration(days: 4)),
        note: 'Landing page klien',
      ),
      TransactionModel(
        title: 'Uang Jajan',
        amount: 500000,
        type: 'income',
        categoryId: getCatId('Uang Jajan'),
        categoryName: 'Uang Jajan',
        accountId: cashId,
        accountName: 'UANG TUNAI',
        date: now.subtract(const Duration(days: 5)),
      ),
      TransactionModel(
        title: 'Makan Malam Resto',
        amount: 120000,
        type: 'expense',
        categoryId: getCatId('Makanan & Minuman'),
        categoryName: 'Makanan & Minuman',
        accountId: walletId,
        accountName: 'GOPAY',
        date: now.subtract(const Duration(days: 1)),
        note: 'Makan bersama',
      ),
      TransactionModel(
        title: 'Bensin & Tol',
        amount: 150000,
        type: 'expense',
        categoryId: getCatId('Transportasi'),
        categoryName: 'Transportasi',
        accountId: cashId,
        accountName: 'UANG TUNAI',
        date: now.subtract(const Duration(days: 2)),
      ),
      TransactionModel(
        title: 'Bayar Wifi Bulanan',
        amount: 350000,
        type: 'expense',
        categoryId: getCatId('Tagihan'),
        categoryName: 'Tagihan',
        accountId: bankId,
        accountName: 'BCA',
        date: now.subtract(const Duration(days: 3)),
      ),
      TransactionModel(
        title: 'Belanja Kebutuhan Harian',
        amount: 210000,
        type: 'expense',
        categoryId: getCatId('Belanja'),
        categoryName: 'Belanja',
        accountId: walletId,
        accountName: 'GOPAY',
        date: now.subtract(const Duration(days: 6)),
      ),
    ];

    for (var tx in demoTransactions) {
      await insertTransaction(tx, userId: userId);
    }

    final demoDebts = [
      DebtModel(
        personName: 'Raka Pratama',
        title: 'Cicilan Laptop Kerja',
        amount: 2000000,
        paidAmount: 500000,
        type: 'payable',
        dueDate: now.add(const Duration(days: 25)),
        note: 'Cicilan bulan ke-2',
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      DebtModel(
        personName: 'Andi Wijaya',
        title: 'Talangan Tiket Kereta',
        amount: 450000,
        paidAmount: 0,
        type: 'receivable',
        dueDate: now.add(const Duration(days: 7)),
        note: 'Janji transfer minggu depan',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      DebtModel(
        personName: 'Siti Aminah',
        title: 'Patungan Kado Wisuda',
        amount: 150000,
        paidAmount: 150000,
        type: 'payable',
        isPaid: true,
        createdAt: now.subtract(const Duration(days: 14)),
      ),
    ];

    for (var d in demoDebts) {
      await insertDebt(d, userId: userId);
    }
  }

  // RESET ALL DATA (per user)
  Future<void> clearAllData({required int userId}) async {
    final db = await instance.database;
    await db.delete('transactions', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('debts', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('accounts', where: 'user_id = ?', whereArgs: [userId]);
    await _seedDefaultAccounts(db, userId);
  }
}
