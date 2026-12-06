import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/savings_goal_model.dart';
import '../models/savings_transaction_model.dart';
import '../models/reminder_model.dart';

class FinanceProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<TransactionModel> _transactions = [];
  List<CategoryModel> _categories = [];
  List<BudgetModel> _budgets = [];
  List<SavingsGoalModel> _savingsGoals = [];
  List<ReminderModel> _reminders = [];

  bool _isLoading = false;
  String _selectedPeriod = 'monthly'; // 'daily', 'weekly', 'monthly', 'yearly'
  String _transactionTypeFilter = 'all'; // 'all', 'income', 'expense', 'savings'
  int? _selectedCategoryFilter;
  DateTimeRange? _selectedDateRange;
  String _searchQuery = '';

  // Getters
  List<TransactionModel> get transactions => _transactions;
  List<CategoryModel> get categories => _categories;
  List<BudgetModel> get budgets => _budgets;
  List<SavingsGoalModel> get savingsGoals => _savingsGoals;
  List<ReminderModel> get reminders => _reminders;
  bool get isLoading => _isLoading;
  String get selectedPeriod => _selectedPeriod;
  String get transactionTypeFilter => _transactionTypeFilter;
  int? get selectedCategoryFilter => _selectedCategoryFilter;
  DateTimeRange? get selectedDateRange => _selectedDateRange;
  String get searchQuery => _searchQuery;

  FinanceProvider() {
    loadAllData();
  }

  Future<void> loadAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _dbHelper.getCategories();
      _budgets = await _dbHelper.getBudgets();
      _savingsGoals = await _dbHelper.getSavingsGoals();
      _reminders = await _dbHelper.getReminders();
      await fetchTransactions();
    } catch (e) {
      debugPrint('Error loading data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTransactions() async {
    _transactions = await _dbHelper.getTransactions(
      type: _transactionTypeFilter != 'all' ? _transactionTypeFilter : null,
      categoryId: _selectedCategoryFilter,
      startDate: _selectedDateRange?.start,
      endDate: _selectedDateRange?.end,
      searchQuery: _searchQuery,
    );
    notifyListeners();
  }

  // Filter setters
  void setTransactionTypeFilter(String type) {
    _transactionTypeFilter = type;
    fetchTransactions();
  }

  void setCategoryFilter(int? categoryId) {
    _selectedCategoryFilter = categoryId;
    fetchTransactions();
  }

  void setDateRangeFilter(DateTimeRange? range) {
    _selectedDateRange = range;
    fetchTransactions();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    fetchTransactions();
  }

  void setPeriod(String period) {
    _selectedPeriod = period;
    notifyListeners();
  }

  void clearFilters() {
    _transactionTypeFilter = 'all';
    _selectedCategoryFilter = null;
    _selectedDateRange = null;
    _searchQuery = '';
    fetchTransactions();
  }

  // CALCULATIONS
  double getTotalIncome({bool thisMonthOnly = false}) {
    final now = DateTime.now();
    return _transactions
        .where((tx) => tx.type == 'income')
        .where((tx) => !thisMonthOnly || (tx.date.year == now.year && tx.date.month == now.month))
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double getTotalExpense({bool thisMonthOnly = false}) {
    final now = DateTime.now();
    return _transactions
        .where((tx) => tx.type == 'expense')
        .where((tx) => !thisMonthOnly || (tx.date.year == now.year && tx.date.month == now.month))
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double getTotalSavingsDeposits() {
    return _transactions
        .where((tx) => tx.type == 'savings_deposit')
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double getTotalSavingsWithdrawals() {
    return _transactions
        .where((tx) => tx.type == 'savings_withdraw')
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double getMainBalance(double initialBalance) {
    return initialBalance +
        getTotalIncome() -
        getTotalExpense() -
        getTotalSavingsDeposits() +
        getTotalSavingsWithdrawals();
  }

  double getTotalSavingsAccumulated() {
    return _savingsGoals.fold(0.0, (sum, goal) => sum + goal.currentAmount);
  }

  // BUDGET CALCULATIONS
  double getBudgetUsedAmount(BudgetModel budget) {
    final now = DateTime.now();
    DateTime startDate;

    if (budget.period == 'daily') {
      startDate = DateTime(now.year, now.month, now.day);
    } else if (budget.period == 'weekly') {
      startDate = now.subtract(Duration(days: now.weekday - 1));
      startDate = DateTime(startDate.year, startDate.month, startDate.day);
    } else {
      // monthly
      startDate = DateTime(now.year, now.month, 1);
    }

    return _transactions
        .where((tx) => tx.type == 'expense')
        .where((tx) => tx.categoryId == budget.categoryId || tx.categoryName.toLowerCase() == budget.categoryName.toLowerCase())
        .where((tx) => tx.date.isAfter(startDate.subtract(const Duration(seconds: 1))))
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  // EXPENSE BY CATEGORY MAP
  Map<String, double> getExpenseByCategoryMap({bool currentMonthOnly = true}) {
    final Map<String, double> result = {};
    final now = DateTime.now();

    final expenseTxs = _transactions.where((tx) {
      if (tx.type != 'expense') return false;
      if (currentMonthOnly) {
        return tx.date.year == now.year && tx.date.month == now.month;
      }
      return true;
    });

    for (var tx in expenseTxs) {
      result[tx.categoryName] = (result[tx.categoryName] ?? 0.0) + tx.amount;
    }

    return result;
  }

  // DAILY COMPARISON FOR CHARTS
  List<Map<String, dynamic>> getDailyComparisonData({int days = 7}) {
    final now = DateTime.now();
    final List<Map<String, dynamic>> list = [];

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayStart = DateTime(date.year, date.month, date.day);
      final dayEnd = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final dayIncomes = _transactions
          .where((tx) => tx.type == 'income' && tx.date.isAfter(dayStart) && tx.date.isBefore(dayEnd))
          .fold(0.0, (s, tx) => s + tx.amount);

      final dayExpenses = _transactions
          .where((tx) => tx.type == 'expense' && tx.date.isAfter(dayStart) && tx.date.isBefore(dayEnd))
          .fold(0.0, (s, tx) => s + tx.amount);

      list.add({
        'date': date,
        'income': dayIncomes,
        'expense': dayExpenses,
      });
    }

    return list;
  }

  // TRANSACTION CRUD
  Future<void> addTransaction(TransactionModel tx) async {
    await _dbHelper.insertTransaction(tx);
    await fetchTransactions();
  }

  Future<void> updateTransaction(TransactionModel tx) async {
    await _dbHelper.updateTransaction(tx);
    await fetchTransactions();
  }

  Future<void> deleteTransaction(int id) async {
    await _dbHelper.deleteTransaction(id);
    await fetchTransactions();
  }

  // CATEGORY CRUD
  Future<void> addCategory(CategoryModel cat) async {
    await _dbHelper.insertCategory(cat);
    _categories = await _dbHelper.getCategories();
    notifyListeners();
  }

  Future<void> updateCategory(CategoryModel cat) async {
    await _dbHelper.updateCategory(cat);
    _categories = await _dbHelper.getCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(int id) async {
    await _dbHelper.deleteCategory(id);
    _categories = await _dbHelper.getCategories();
    notifyListeners();
  }

  // BUDGET CRUD
  Future<void> addBudget(BudgetModel b) async {
    await _dbHelper.insertBudget(b);
    _budgets = await _dbHelper.getBudgets();
    notifyListeners();
  }

  Future<void> updateBudget(BudgetModel b) async {
    await _dbHelper.updateBudget(b);
    _budgets = await _dbHelper.getBudgets();
    notifyListeners();
  }

  Future<void> deleteBudget(int id) async {
    await _dbHelper.deleteBudget(id);
    _budgets = await _dbHelper.getBudgets();
    notifyListeners();
  }

  // SAVINGS GOAL CRUD & TRANSACTIONS
  Future<void> addSavingsGoal(SavingsGoalModel goal) async {
    await _dbHelper.insertSavingsGoal(goal);
    _savingsGoals = await _dbHelper.getSavingsGoals();
    notifyListeners();
  }

  Future<void> updateSavingsGoal(SavingsGoalModel goal) async {
    await _dbHelper.updateSavingsGoal(goal);
    _savingsGoals = await _dbHelper.getSavingsGoals();
    notifyListeners();
  }

  Future<void> deleteSavingsGoal(int id) async {
    await _dbHelper.deleteSavingsGoal(id);
    _savingsGoals = await _dbHelper.getSavingsGoals();
    await fetchTransactions();
    notifyListeners();
  }

  Future<void> depositOrWithdrawSavings({
    required SavingsGoalModel goal,
    required double amount,
    required String type, // 'deposit' or 'withdraw'
    required String note,
  }) async {
    final stx = SavingsTransactionModel(
      savingsGoalId: goal.id!,
      amount: amount,
      type: type,
      date: DateTime.now(),
      note: note,
    );

    await _dbHelper.insertSavingsTransaction(stx, goal);
    _savingsGoals = await _dbHelper.getSavingsGoals();
    await fetchTransactions();
    notifyListeners();
  }

  Future<List<SavingsTransactionModel>> getSavingsTransactions(int goalId) async {
    return await _dbHelper.getSavingsTransactions(goalId);
  }

  // REMINDERS
  Future<void> toggleReminder(ReminderModel reminder) async {
    final updated = reminder.copyWith(isEnabled: !reminder.isEnabled);
    await _dbHelper.updateReminder(updated);
    _reminders = await _dbHelper.getReminders();
    notifyListeners();
  }

  // DEMO DATA & RESET
  Future<void> seedDemoData() async {
    _isLoading = true;
    notifyListeners();
    await _dbHelper.seedDemoData();
    await loadAllData();
  }

  Future<void> clearAllData() async {
    _isLoading = true;
    notifyListeners();
    await _dbHelper.clearAllData();
    await loadAllData();
  }
}
