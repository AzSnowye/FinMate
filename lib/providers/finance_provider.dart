import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/account_model.dart';
import '../models/category_model.dart';
import '../models/debt_model.dart';
import '../models/transaction_model.dart';

class FinanceProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  int? _userId;
  List<TransactionModel> _transactions = [];
  List<CategoryModel> _categories = [];
  List<AccountModel> _accounts = [];
  List<DebtModel> _debts = [];

  bool _isLoading = false;
  String _transactionTypeFilter = 'all'; // 'all', 'income', 'expense'
  int? _selectedAccountFilter;
  DateTimeRange? _selectedDateRange;
  String _searchQuery = '';

  // Getters
  int? get userId => _userId;
  List<TransactionModel> get transactions => _transactions;
  List<CategoryModel> get categories => _categories;
  List<AccountModel> get accounts => _accounts;
  List<DebtModel> get debts => _debts;
  bool get isLoading => _isLoading;
  String get transactionTypeFilter => _transactionTypeFilter;
  int? get selectedAccountFilter => _selectedAccountFilter;
  DateTimeRange? get selectedDateRange => _selectedDateRange;
  String get searchQuery => _searchQuery;

  void setUserId(int? userId) {
    if (_userId == userId) return;
    _userId = userId;

    if (userId == null) {
      _transactions = [];
      _categories = [];
      _accounts = [];
      _debts = [];
      _transactionTypeFilter = 'all';
      _selectedAccountFilter = null;
      _selectedDateRange = null;
      _searchQuery = '';
      _isLoading = false;
      notifyListeners();
      return;
    }

    loadAllData();
  }

  Future<void> loadAllData() async {
    final uid = _userId;
    if (uid == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _dbHelper.getCategories(userId: uid);
      _accounts = await _dbHelper.getAccounts(userId: uid);
      _debts = await _dbHelper.getDebts(userId: uid);
      await fetchTransactions();
    } catch (e) {
      debugPrint('Error loading data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTransactions() async {
    final uid = _userId;
    if (uid == null) return;

    _transactions = await _dbHelper.getTransactions(
      userId: uid,
      type: _transactionTypeFilter != 'all' ? _transactionTypeFilter : null,
      accountId: _selectedAccountFilter,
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

  void setAccountFilter(int? accountId) {
    _selectedAccountFilter = accountId;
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

  void clearFilters() {
    _transactionTypeFilter = 'all';
    _selectedAccountFilter = null;
    _selectedDateRange = null;
    _searchQuery = '';
    fetchTransactions();
  }

  // CALCULATIONS
  double getTotalAccountsBalance() {
    return _accounts.fold(0.0, (sum, acc) => sum + acc.balance);
  }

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

  double getTotalPayableRemaining() {
    return _debts
        .where((d) => d.type == 'payable' && !d.isPaid)
        .fold(0.0, (sum, d) => sum + d.remainingAmount);
  }

  double getTotalReceivableRemaining() {
    return _debts
        .where((d) => d.type == 'receivable' && !d.isPaid)
        .fold(0.0, (sum, d) => sum + d.remainingAmount);
  }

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
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.insertTransaction(tx, userId: uid);
    _accounts = await _dbHelper.getAccounts(userId: uid);
    await fetchTransactions();
  }

  Future<void> updateTransaction(TransactionModel tx) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.updateTransaction(tx, userId: uid);
    _accounts = await _dbHelper.getAccounts(userId: uid);
    await fetchTransactions();
  }

  Future<void> deleteTransaction(int id) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.deleteTransaction(id, userId: uid);
    _accounts = await _dbHelper.getAccounts(userId: uid);
    await fetchTransactions();
  }

  // CATEGORY CRUD
  Future<void> addCategory(CategoryModel cat) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.insertCategory(cat, userId: uid);
    _categories = await _dbHelper.getCategories(userId: uid);
    notifyListeners();
  }

  Future<void> updateCategory(CategoryModel cat) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.updateCategory(cat, userId: uid);
    _categories = await _dbHelper.getCategories(userId: uid);
    notifyListeners();
  }

  Future<void> deleteCategory(int id) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.deleteCategory(id, userId: uid);
    _categories = await _dbHelper.getCategories(userId: uid);
    notifyListeners();
  }

  // ACCOUNT (REKENING) CRUD
  Future<void> addAccount(AccountModel account) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.insertAccount(account, userId: uid);
    _accounts = await _dbHelper.getAccounts(userId: uid);
    notifyListeners();
  }

  Future<void> updateAccount(AccountModel account) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.updateAccount(account, userId: uid);
    _accounts = await _dbHelper.getAccounts(userId: uid);
    notifyListeners();
  }

  Future<void> deleteAccount(int id) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.deleteAccount(id, userId: uid);
    _accounts = await _dbHelper.getAccounts(userId: uid);
    notifyListeners();
  }

  // DEBT (HUTANG & PIUTANG) CRUD
  Future<void> addDebt(DebtModel debt) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.insertDebt(debt, userId: uid);
    _debts = await _dbHelper.getDebts(userId: uid);
    notifyListeners();
  }

  Future<void> updateDebt(DebtModel debt) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.updateDebt(debt, userId: uid);
    _debts = await _dbHelper.getDebts(userId: uid);
    notifyListeners();
  }

  Future<void> deleteDebt(int id) async {
    final uid = _userId;
    if (uid == null) return;
    await _dbHelper.deleteDebt(id, userId: uid);
    _debts = await _dbHelper.getDebts(userId: uid);
    notifyListeners();
  }

  Future<void> recordDebtPayment({
    required DebtModel debt,
    required double paymentAmount,
    AccountModel? account,
  }) async {
    final uid = _userId;
    if (uid == null) return;

    final updatedPaid = (debt.paidAmount + paymentAmount).clamp(0.0, debt.amount);
    final isNowPaid = updatedPaid >= debt.amount;

    final updatedDebt = debt.copyWith(
      paidAmount: updatedPaid,
      isPaid: isNowPaid,
    );
    await _dbHelper.updateDebt(updatedDebt, userId: uid);

    if (account != null) {
      final txType = debt.type == 'payable' ? 'expense' : 'income';
      final txTitle = debt.type == 'payable'
          ? 'Bayar Hutang: ${debt.personName}'
          : 'Terima Piutang: ${debt.personName}';

      await _dbHelper.insertTransaction(
        TransactionModel(
          title: txTitle,
          amount: paymentAmount,
          type: txType,
          categoryId: null,
          categoryName: debt.type == 'payable' ? 'Bayar Hutang' : 'Terima Piutang',
          accountId: account.id,
          accountName: account.name,
          date: DateTime.now(),
          note: debt.title,
        ),
        userId: uid,
      );
      _accounts = await _dbHelper.getAccounts(userId: uid);
      await fetchTransactions();
    }

    _debts = await _dbHelper.getDebts(userId: uid);
    notifyListeners();
  }

  // DEMO DATA & RESET
  Future<void> seedDemoData() async {
    final uid = _userId;
    if (uid == null) return;
    _isLoading = true;
    notifyListeners();
    await _dbHelper.seedDemoData(userId: uid);
    await loadAllData();
  }

  Future<void> clearAllData() async {
    final uid = _userId;
    if (uid == null) return;
    _isLoading = true;
    notifyListeners();
    await _dbHelper.clearAllData(userId: uid);
    await loadAllData();
  }
}
