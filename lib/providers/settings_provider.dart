import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _userNameKey = 'user_name';
  static const String _initialBalanceKey = 'initial_balance';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _budgetPeriodStartKey = 'budget_period_start';

  ThemeMode _themeMode = ThemeMode.system;
  String _userName = 'Pengguna';
  double _initialBalance = 0.0;
  bool _notificationsEnabled = true;
  int _budgetPeriodStartDay = 1; // 1st day of month

  ThemeMode get themeMode => _themeMode;
  String get userName => _userName;
  double get initialBalance => _initialBalance;
  bool get notificationsEnabled => _notificationsEnabled;
  int get budgetPeriodStartDay => _budgetPeriodStartDay;

  SettingsProvider() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    final themeStr = prefs.getString(_themeKey) ?? 'system';
    if (themeStr == 'light') {
      _themeMode = ThemeMode.light;
    } else if (themeStr == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }

    _userName = prefs.getString(_userNameKey) ?? 'Pengguna';
    _initialBalance = prefs.getDouble(_initialBalanceKey) ?? 0.0;
    _notificationsEnabled = prefs.getBool(_notificationsKey) ?? true;
    _budgetPeriodStartDay = prefs.getInt(_budgetPeriodStartKey) ?? 1;

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    String modeStr = 'system';
    if (mode == ThemeMode.light) modeStr = 'light';
    if (mode == ThemeMode.dark) modeStr = 'dark';
    await prefs.setString(_themeKey, modeStr);
  }

  Future<void> setUserName(String name) async {
    _userName = name;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
  }

  Future<void> setInitialBalance(double balance) async {
    _initialBalance = balance;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_initialBalanceKey, balance);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
  }

  Future<void> setBudgetPeriodStartDay(int day) async {
    _budgetPeriodStartDay = day;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_budgetPeriodStartKey, day);
  }
}
