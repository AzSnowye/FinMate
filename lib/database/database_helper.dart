import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/savings_goal_model.dart';
import '../models/savings_transaction_model.dart';
import '../models/reminder_model.dart';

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
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category_id INTEGER,
        category_name TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        category_name TEXT NOT NULL,
        target_amount REAL NOT NULL,
        period TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE savings_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        target_amount REAL NOT NULL,
        current_amount REAL NOT NULL DEFAULT 0.0,
        target_date TEXT,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE savings_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        savings_goal_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        time TEXT NOT NULL,
        frequency TEXT NOT NULL DEFAULT 'daily',
        is_enabled INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Seed default categories
    await _seedDefaultCategories(db);
    // Seed default reminders
    await _seedDefaultReminders(db);
  }

  Future<void> _seedDefaultCategories(Database db) async {
    final defaultIncome = [
      {'name': 'Uang Jajan', 'icon': Icons.attach_money.codePoint, 'color': 0xFF10B981},
      {'name': 'Gaji', 'icon': Icons.work.codePoint, 'color': 0xFF3B82F6},
      {'name': 'Freelance', 'icon': Icons.laptop.codePoint, 'color': 0xFF8B5CF6},
      {'name': 'Bonus', 'icon': Icons.card_giftcard.codePoint, 'color': 0xFFEC4899},
      {'name': 'Hadiah', 'icon': Icons.card_giftcard.codePoint, 'color': 0xFFF59E0B},
      {'name': 'Pemasukan Lainnya', 'icon': Icons.savings.codePoint, 'color': 0xFF6366F1},
    ];

    for (var cat in defaultIncome) {
      await db.insert('categories', {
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
      {'name': 'Pendidikan', 'icon': Icons.school.codePoint, 'color': 0xFF3B82F6},
      {'name': 'Hiburan', 'icon': Icons.movie.codePoint, 'color': 0xFFEC4899},
      {'name': 'Belanja', 'icon': Icons.shopping_bag.codePoint, 'color': 0xFF8B5CF6},
      {'name': 'Tagihan', 'icon': Icons.receipt_long.codePoint, 'color': 0xFF14B8A6},
      {'name': 'Kesehatan', 'icon': Icons.local_hospital.codePoint, 'color': 0xFF10B981},
      {'name': 'Pengeluaran Lainnya', 'icon': Icons.drive_eta.codePoint, 'color': 0xFF64748B},
    ];

    for (var cat in defaultExpense) {
      await db.insert('categories', {
        'name': cat['name'],
        'type': 'expense',
        'icon_code': cat['icon'],
        'color_value': cat['color'],
        'is_default': 1,
      });
    }
  }

  Future<void> _seedDefaultReminders(Database db) async {
    final reminders = [
      {'title': 'Catat pengeluaran harian', 'time': '20:00', 'frequency': 'daily', 'is_enabled': 1},
      {'title': 'Cek status anggaran bulanan', 'time': '09:00', 'frequency': 'weekly', 'is_enabled': 1},
      {'title': 'Setor tabungan rutin', 'time': '10:00', 'frequency': 'weekly', 'is_enabled': 1},
    ];

    for (var r in reminders) {
      await db.insert('reminders', r);
    }
  }

  // CATEGORY OPERATIONS
  Future<List<CategoryModel>> getCategories({String? type}) async {
    final db = await instance.database;
    final whereClause = type != null ? 'type = ?' : null;
    final whereArgs = type != null ? [type] : null;

    final result = await db.query(
      'categories',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'name ASC',
    );
    return result.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<int> insertCategory(CategoryModel category) async {
    final db = await instance.database;
    return await db.insert('categories', category.toMap());
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await instance.database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await instance.database;
    return await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // TRANSACTION OPERATIONS
  Future<List<TransactionModel>> getTransactions({
    String? type,
    int? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  }) async {
    final db = await instance.database;
    List<String> whereClauses = [];
    List<dynamic> whereArgs = [];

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

    final whereString = whereClauses.isNotEmpty ? whereClauses.join(' AND ') : null;

    final result = await db.query(
      'transactions',
      where: whereString,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'date DESC, id DESC',
    );

    return result.map((map) => TransactionModel.fromMap(map)).toList();
  }

  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await instance.database;
    return await db.insert('transactions', transaction.toMap());
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await instance.database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await instance.database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // BUDGET OPERATIONS
  Future<List<BudgetModel>> getBudgets() async {
    final db = await instance.database;
    final result = await db.query('budgets', orderBy: 'id DESC');
    return result.map((map) => BudgetModel.fromMap(map)).toList();
  }

  Future<int> insertBudget(BudgetModel budget) async {
    final db = await instance.database;
    return await db.insert('budgets', budget.toMap());
  }

  Future<int> updateBudget(BudgetModel budget) async {
    final db = await instance.database;
    return await db.update(
      'budgets',
      budget.toMap(),
      where: 'id = ?',
      whereArgs: [budget.id],
    );
  }

  Future<int> deleteBudget(int id) async {
    final db = await instance.database;
    return await db.delete(
      'budgets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // SAVINGS GOAL OPERATIONS
  Future<List<SavingsGoalModel>> getSavingsGoals() async {
    final db = await instance.database;
    final result = await db.query('savings_goals', orderBy: 'id DESC');
    return result.map((map) => SavingsGoalModel.fromMap(map)).toList();
  }

  Future<int> insertSavingsGoal(SavingsGoalModel goal) async {
    final db = await instance.database;
    return await db.insert('savings_goals', goal.toMap());
  }

  Future<int> updateSavingsGoal(SavingsGoalModel goal) async {
    final db = await instance.database;
    return await db.update(
      'savings_goals',
      goal.toMap(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  Future<int> deleteSavingsGoal(int id) async {
    final db = await instance.database;
    // Also delete associated savings transactions
    await db.delete(
      'savings_transactions',
      where: 'savings_goal_id = ?',
      whereArgs: [id],
    );
    return await db.delete(
      'savings_goals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // SAVINGS TRANSACTION OPERATIONS
  Future<List<SavingsTransactionModel>> getSavingsTransactions(int savingsGoalId) async {
    final db = await instance.database;
    final result = await db.query(
      'savings_transactions',
      where: 'savings_goal_id = ?',
      whereArgs: [savingsGoalId],
      orderBy: 'date DESC',
    );
    return result.map((map) => SavingsTransactionModel.fromMap(map)).toList();
  }

  Future<int> insertSavingsTransaction(
    SavingsTransactionModel tx,
    SavingsGoalModel goal,
  ) async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      final txId = await txn.insert('savings_transactions', tx.toMap());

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
        where: 'id = ?',
        whereArgs: [goal.id],
      );

      // Record in main transactions table for tracking history (transfer type)
      final mainTxType = tx.type == 'deposit' ? 'savings_deposit' : 'savings_withdraw';
      final mainTxTitle = tx.type == 'deposit'
          ? 'Setor Tabungan: ${goal.title}'
          : 'Tarik Tabungan: ${goal.title}';

      await txn.insert('transactions', {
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
  Future<List<ReminderModel>> getReminders() async {
    final db = await instance.database;
    final result = await db.query('reminders');
    return result.map((map) => ReminderModel.fromMap(map)).toList();
  }

  Future<int> updateReminder(ReminderModel reminder) async {
    final db = await instance.database;
    return await db.update(
      'reminders',
      reminder.toMap(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  // DEMO DATA SEEDING
  Future<void> seedDemoData() async {
    final db = await instance.database;

    // Clear existing user data
    await db.delete('transactions');
    await db.delete('budgets');
    await db.delete('savings_goals');
    await db.delete('savings_transactions');

    final now = DateTime.now();
    final currentMonthStart = DateTime(now.year, now.month, 1);

    // Get category IDs
    final categories = await getCategories();
    int? getCatId(String name) {
      final found = categories.where((c) => c.name.toLowerCase() == name.toLowerCase()).toList();
      return found.isNotEmpty ? found.first.id : null;
    }

    // Seed Transactions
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
      await insertTransaction(tx);
    }

    // Seed Budgets
    final defaultBudgets = [
      BudgetModel(
        categoryId: getCatId('Makanan & Minuman') ?? 1,
        categoryName: 'Makanan & Minuman',
        targetAmount: 1500000,
        period: 'monthly',
        iconCode: Icons.fastfood.codePoint,
        colorValue: 0xFFEF4444,
      ),
      BudgetModel(
        categoryId: getCatId('Transportasi') ?? 2,
        categoryName: 'Transportasi',
        targetAmount: 500000,
        period: 'monthly',
        iconCode: Icons.directions_bus.codePoint,
        colorValue: 0xFFF59E0B,
      ),
      BudgetModel(
        categoryId: getCatId('Hiburan') ?? 4,
        categoryName: 'Hiburan',
        targetAmount: 400000,
        period: 'monthly',
        iconCode: Icons.movie.codePoint,
        colorValue: 0xFFEC4899,
      ),
    ];

    for (var b in defaultBudgets) {
      await insertBudget(b);
    }

    // Seed Savings Goals
    final laptopGoal = SavingsGoalModel(
      title: 'Tabungan Laptop Pro',
      targetAmount: 12000000,
      currentAmount: 0.0,
      targetDate: DateTime.now().add(const Duration(days: 180)),
      iconCode: Icons.laptop.codePoint,
      colorValue: 0xFF3B82F6,
    );
    final goalId = await insertSavingsGoal(laptopGoal);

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
    );

    final emergencyGoal = SavingsGoalModel(
      title: 'Dana Darurat',
      targetAmount: 5000000,
      currentAmount: 0.0,
      targetDate: DateTime.now().add(const Duration(days: 365)),
      iconCode: Icons.savings.codePoint,
      colorValue: 0xFF10B981,
    );
    final emergencyId = await insertSavingsGoal(emergencyGoal);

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
    );
  }

  // RESET ALL DATA
  Future<void> clearAllData() async {
    final db = await instance.database;
    await db.delete('transactions');
    await db.delete('budgets');
    await db.delete('savings_goals');
    await db.delete('savings_transactions');
  }
}
