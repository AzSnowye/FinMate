import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/savings_goal_model.dart';
import '../models/savings_transaction_model.dart';
import '../models/reminder_model.dart';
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
      version: 2,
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
        initial_balance REAL NOT NULL DEFAULT 0.0,
        created_at TEXT NOT NULL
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
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL DEFAULT 1,
        category_id INTEGER NOT NULL,
        category_name TEXT NOT NULL,
        target_amount REAL NOT NULL,
        period TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE savings_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL DEFAULT 1,
        title TEXT NOT NULL,
        target_amount REAL NOT NULL,
        current_amount REAL NOT NULL DEFAULT 0.0,
        target_date TEXT,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE savings_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL DEFAULT 1,
        savings_goal_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL DEFAULT 1,
        title TEXT NOT NULL,
        time TEXT NOT NULL,
        frequency TEXT NOT NULL DEFAULT 'daily',
        is_enabled INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    final demoUserId = await _seedDefaultDemoUser(db);
    await _seedDefaultCategories(db, demoUserId);
    await _seedDefaultReminders(db, demoUserId);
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
          initial_balance REAL NOT NULL DEFAULT 0.0,
          created_at TEXT NOT NULL
        )
      ''');

      final existingUsers = await db.query('users', limit: 1);
      if (existingUsers.isEmpty) {
        await _seedDefaultDemoUser(db);
      }

      const tablesToMigrate = [
        'categories',
        'transactions',
        'budgets',
        'savings_goals',
        'savings_transactions',
        'reminders',
      ];
      for (final table in tablesToMigrate) {
        final cols = await db.rawQuery('PRAGMA table_info($table)');
        final hasUserId = cols.any((c) => c['name'] == 'user_id');
        if (!hasUserId) {
          await db.execute('ALTER TABLE $table ADD COLUMN user_id INTEGER NOT NULL DEFAULT 1');
        }
      }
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
      'initial_balance': 5000000.0,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _seedDefaultCategories(DatabaseExecutor db, int userId) async {
    final defaultIncome = [
      {'name': 'Uang Jajan', 'icon': Icons.attach_money.codePoint, 'color': 0xFF16A34A},
      {'name': 'Gaji', 'icon': Icons.work.codePoint, 'color': 0xFF10B981},
      {'name': 'Freelance', 'icon': Icons.laptop.codePoint, 'color': 0xFF047857},
      {'name': 'Bonus', 'icon': Icons.card_giftcard.codePoint, 'color': 0xFF0D9488},
      {'name': 'Hadiah', 'icon': Icons.card_giftcard.codePoint, 'color': 0xFF34D399},
      {'name': 'Pemasukan Lainnya', 'icon': Icons.savings.codePoint, 'color': 0xFF65A30D},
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
      {'name': 'Pendidikan', 'icon': Icons.school.codePoint, 'color': 0xFF047857},
      {'name': 'Hiburan', 'icon': Icons.movie.codePoint, 'color': 0xFF0D9488},
      {'name': 'Belanja', 'icon': Icons.shopping_bag.codePoint, 'color': 0xFF10B981},
      {'name': 'Tagihan', 'icon': Icons.receipt_long.codePoint, 'color': 0xFF16A34A},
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

  Future<void> _seedDefaultReminders(DatabaseExecutor db, int userId) async {
    final reminders = [
      {'title': 'Catat pengeluaran harian', 'time': '20:00', 'frequency': 'daily', 'is_enabled': 1},
      {'title': 'Cek status anggaran bulanan', 'time': '09:00', 'frequency': 'weekly', 'is_enabled': 1},
      {'title': 'Setor tabungan rutin', 'time': '10:00', 'frequency': 'weekly', 'is_enabled': 1},
    ];

    for (var r in reminders) {
      await db.insert('reminders', {
        'user_id': userId,
        ...r,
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
    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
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
        'initial_balance': initialBalance,
        'created_at': createdAt.toIso8601String(),
      });

      await _seedDefaultCategories(txn, userId);
      await _seedDefaultReminders(txn, userId);

      return UserModel(
        id: userId,
        name: name.trim(),
        email: normalizedEmail,
        passwordHash: passwordHash,
        salt: salt,
        initialBalance: initialBalance,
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
    await db.update(
      'users',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> updateUserInitialBalance(int userId, double balance) async {
    final db = await instance.database;
    await db.update(
      'users',
      {'initial_balance': balance},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // CATEGORY OPERATIONS
  Future<List<CategoryModel>> getCategories({required int userId, String? type}) async {
    final db = await instance.database;
    final whereClause = type != null ? 'user_id = ? AND type = ?' : 'user_id = ?';
    final whereArgs = type != null ? [userId, type] : [userId];

    final result = await db.query(
      'categories',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'name ASC',
    );
    return result.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<int> insertCategory(CategoryModel category, {required int userId}) async {
    final db = await instance.database;
    return await db.insert('categories', {
      ...category.toMap(),
      'user_id': userId,
    });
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
    return await db.delete(
      'categories',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // TRANSACTION OPERATIONS
  Future<List<TransactionModel>> getTransactions({
    required int userId,
    String? type,
    int? categoryId,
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

    if (startDate != null) {
      whereClauses.add('date >= ?');
      whereArgs.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      whereClauses.add('date <= ?');
      whereArgs.add(endDate.toIso8601String());
    }

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      whereClauses.add('(title LIKE ? OR category_name LIKE ? OR note LIKE ?)');
      final term = '%${searchQuery.trim()}%';
      whereArgs.addAll([term, term, term]);
    }

    final whereString = whereClauses.join(' AND ');

    final result = await db.query(
      'transactions',
      where: whereString,
      whereArgs: whereArgs,
      orderBy: 'date DESC, id DESC',
    );

    return result.map((map) => TransactionModel.fromMap(map)).toList();
  }

  Future<int> insertTransaction(TransactionModel transaction, {required int userId}) async {
    final db = await instance.database;
    return await db.insert('transactions', {
      ...transaction.toMap(),
      'user_id': userId,
    });
  }

  Future<int> updateTransaction(TransactionModel transaction, {required int userId}) async {
    final db = await instance.database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [transaction.id, userId],
    );
  }

  Future<int> deleteTransaction(int id, {required int userId}) async {
    final db = await instance.database;
    return await db.delete(
      'transactions',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // BUDGET OPERATIONS
  Future<List<BudgetModel>> getBudgets({required int userId}) async {
    final db = await instance.database;
    final result = await db.query(
      'budgets',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return result.map((map) => BudgetModel.fromMap(map)).toList();
  }

  Future<int> insertBudget(BudgetModel budget, {required int userId}) async {
    final db = await instance.database;
    return await db.insert('budgets', {
      ...budget.toMap(),
      'user_id': userId,
    });
  }

  Future<int> updateBudget(BudgetModel budget, {required int userId}) async {
    final db = await instance.database;
    return await db.update(
      'budgets',
      budget.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [budget.id, userId],
    );
  }

  Future<int> deleteBudget(int id, {required int userId}) async {
    final db = await instance.database;
    return await db.delete(
      'budgets',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // SAVINGS GOAL OPERATIONS
  Future<List<SavingsGoalModel>> getSavingsGoals({required int userId}) async {
    final db = await instance.database;
    final result = await db.query(
      'savings_goals',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return result.map((map) => SavingsGoalModel.fromMap(map)).toList();
  }

  Future<int> insertSavingsGoal(SavingsGoalModel goal, {required int userId}) async {
    final db = await instance.database;
    return await db.insert('savings_goals', {
      ...goal.toMap(),
      'user_id': userId,
    });
  }

  Future<int> updateSavingsGoal(SavingsGoalModel goal, {required int userId}) async {
    final db = await instance.database;
    return await db.update(
      'savings_goals',
      goal.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [goal.id, userId],
    );
  }

  Future<int> deleteSavingsGoal(int id, {required int userId}) async {
    final db = await instance.database;
    await db.delete(
      'savings_transactions',
      where: 'savings_goal_id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
    return await db.delete(
      'savings_goals',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // SAVINGS TRANSACTION OPERATIONS
  Future<List<SavingsTransactionModel>> getSavingsTransactions(
    int savingsGoalId, {
    required int userId,
  }) async {
    final db = await instance.database;
    final result = await db.query(
      'savings_transactions',
      where: 'savings_goal_id = ? AND user_id = ?',
      whereArgs: [savingsGoalId, userId],
      orderBy: 'date DESC',
    );
    return result.map((map) => SavingsTransactionModel.fromMap(map)).toList();
  }

  Future<int> insertSavingsTransaction(
    SavingsTransactionModel tx,
    SavingsGoalModel goal, {
    required int userId,
  }) async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      final txId = await txn.insert('savings_transactions', {
        ...tx.toMap(),
        'user_id': userId,
      });

      double newCurrentAmount = goal.currentAmount;
      if (tx.type == 'deposit') {
        newCurrentAmount += tx.amount;
      } else if (tx.type == 'withdraw') {
        newCurrentAmount -= tx.amount;
        if (newCurrentAmount < 0) newCurrentAmount = 0;
      }

      await txn.update(
        'savings_goals',
        {'current_amount': newCurrentAmount},
        where: 'id = ? AND user_id = ?',
        whereArgs: [goal.id, userId],
      );

      final mainTxType = tx.type == 'deposit' ? 'savings_deposit' : 'savings_withdraw';
      final mainTxTitle = tx.type == 'deposit'
          ? 'Setor Tabungan: ${goal.title}'
          : 'Tarik Tabungan: ${goal.title}';

      await txn.insert('transactions', {
        'user_id': userId,
        'title': mainTxTitle,
        'amount': tx.amount,
        'type': mainTxType,
        'category_id': null,
        'category_name': 'Tabungan',
        'date': tx.date.toIso8601String(),
        'note': tx.note,
      });

      return txId;
    });
  }

  // REMINDER OPERATIONS
  Future<List<ReminderModel>> getReminders({required int userId}) async {
    final db = await instance.database;
    final result = await db.query(
      'reminders',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return result.map((map) => ReminderModel.fromMap(map)).toList();
  }

  Future<int> updateReminder(ReminderModel reminder, {required int userId}) async {
    final db = await instance.database;
    return await db.update(
      'reminders',
      reminder.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [reminder.id, userId],
    );
  }

  // DEMO DATA SEEDING (per user)
  Future<void> seedDemoData({required int userId}) async {
    final db = await instance.database;

    await db.delete('transactions', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('budgets', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('savings_goals', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('savings_transactions', where: 'user_id = ?', whereArgs: [userId]);

    final now = DateTime.now();
    final currentMonthStart = DateTime(now.year, now.month, 1);

    var categories = await getCategories(userId: userId);
    if (categories.isEmpty) {
      await _seedDefaultCategories(db, userId);
      categories = await getCategories(userId: userId);
    }

    int? getCatId(String name) {
      final found = categories.where((c) => c.name.toLowerCase() == name.toLowerCase()).toList();
      return found.isNotEmpty ? found.first.id : null;
    }

    final demoTransactions = [
      TransactionModel(
        title: 'Gaji Bulanan',
        amount: 5000000,
        type: 'income',
        categoryId: getCatId('Gaji'),
        categoryName: 'Gaji',
        date: currentMonthStart.add(const Duration(days: 1)),
        note: 'Gaji bulan ini',
      ),
      TransactionModel(
        title: 'Uang Jajan Orang Tua',
        amount: 1000000,
        type: 'income',
        categoryId: getCatId('Uang Jajan'),
        categoryName: 'Uang Jajan',
        date: currentMonthStart.add(const Duration(days: 2)),
        note: 'Transfer dari Ibu',
      ),
      TransactionModel(
        title: 'Project Website Freelance',
        amount: 1500000,
        type: 'income',
        categoryId: getCatId('Freelance'),
        categoryName: 'Freelance',
        date: currentMonthStart.add(const Duration(days: 5)),
        note: 'Project landing page',
      ),
      TransactionModel(
        title: 'Makan Malam Resto',
        amount: 85000,
        type: 'expense',
        categoryId: getCatId('Makanan & Minuman'),
        categoryName: 'Makanan & Minuman',
        date: now.subtract(const Duration(days: 1)),
        note: 'Sama teman-teman',
      ),
      TransactionModel(
        title: 'Bensin & Tol',
        amount: 150000,
        type: 'expense',
        categoryId: getCatId('Transportasi'),
        categoryName: 'Transportasi',
        date: now.subtract(const Duration(days: 2)),
        note: 'Bensin Pertamax',
      ),
      TransactionModel(
        title: 'Bayar Wifi Bulanan',
        amount: 350000,
        type: 'expense',
        categoryId: getCatId('Tagihan'),
        categoryName: 'Tagihan',
        date: now.subtract(const Duration(days: 4)),
        note: 'Indihome',
      ),
      TransactionModel(
        title: 'Beli Buku Pemrograman',
        amount: 120000,
        type: 'expense',
        categoryId: getCatId('Pendidikan'),
        categoryName: 'Pendidikan',
        date: now.subtract(const Duration(days: 6)),
        note: 'Buku Flutter',
      ),
      TransactionModel(
        title: 'Nonton Bioskop',
        amount: 75000,
        type: 'expense',
        categoryId: getCatId('Hiburan'),
        categoryName: 'Hiburan',
        date: now.subtract(const Duration(days: 7)),
        note: 'Tiket cinema',
      ),
    ];

    for (var tx in demoTransactions) {
      await insertTransaction(tx, userId: userId);
    }

    final defaultBudgets = [
      BudgetModel(
        categoryId: getCatId('Makanan & Minuman') ?? 1,
        categoryName: 'Makanan & Minuman',
        targetAmount: 1500000,
        period: 'monthly',
        iconCode: Icons.fastfood.codePoint,
        colorValue: 0xFF10B981,
      ),
      BudgetModel(
        categoryId: getCatId('Transportasi') ?? 2,
        categoryName: 'Transportasi',
        targetAmount: 500000,
        period: 'monthly',
        iconCode: Icons.directions_bus.codePoint,
        colorValue: 0xFF047857,
      ),
      BudgetModel(
        categoryId: getCatId('Hiburan') ?? 4,
        categoryName: 'Hiburan',
        targetAmount: 400000,
        period: 'monthly',
        iconCode: Icons.movie.codePoint,
        colorValue: 0xFF0D9488,
      ),
    ];

    for (var b in defaultBudgets) {
      await insertBudget(b, userId: userId);
    }

    final laptopGoal = SavingsGoalModel(
      title: 'Tabungan Laptop Pro',
      targetAmount: 12000000,
      currentAmount: 0.0,
      targetDate: DateTime.now().add(const Duration(days: 180)),
      iconCode: Icons.laptop.codePoint,
      colorValue: 0xFF047857,
    );
    final goalId = await insertSavingsGoal(laptopGoal, userId: userId);

    final updatedLaptopGoal = laptopGoal.copyWith(id: goalId);
    await insertSavingsTransaction(
      SavingsTransactionModel(
        savingsGoalId: goalId,
        amount: 2000000,
        type: 'deposit',
        date: now.subtract(const Duration(days: 3)),
        note: 'Setoran pertama dari bonus',
      ),
      updatedLaptopGoal,
      userId: userId,
    );

    final emergencyGoal = SavingsGoalModel(
      title: 'Dana Darurat',
      targetAmount: 5000000,
      currentAmount: 0.0,
      targetDate: DateTime.now().add(const Duration(days: 365)),
      iconCode: Icons.savings.codePoint,
      colorValue: 0xFF10B981,
    );
    final emergencyId = await insertSavingsGoal(emergencyGoal, userId: userId);

    final updatedEmergencyGoal = emergencyGoal.copyWith(id: emergencyId);
    await insertSavingsTransaction(
      SavingsTransactionModel(
        savingsGoalId: emergencyId,
        amount: 1000000,
        type: 'deposit',
        date: now.subtract(const Duration(days: 5)),
        note: 'Alokasi awal dana darurat',
      ),
      updatedEmergencyGoal,
      userId: userId,
    );
  }

  // RESET ALL DATA (per user)
  Future<void> clearAllData({required int userId}) async {
    final db = await instance.database;
    await db.delete('transactions', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('budgets', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('savings_goals', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('savings_transactions', where: 'user_id = ?', whereArgs: [userId]);
  }
}
