import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  static const String _sessionUserIdKey = 'logged_in_user_id';
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  UserModel? _currentUser;
  bool _isInitializing = true;
  bool _isSubmitting = false;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;
  int? get currentUserId => _currentUser?.id;

  AuthProvider() {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt(_sessionUserIdKey);
      if (userId != null) {
        _currentUser = await _dbHelper.getUserById(userId);
        if (_currentUser == null) {
          await prefs.remove(_sessionUserIdKey);
        }
      }
    } catch (e) {
      debugPrint('Error restoring session: $e');
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final user = await _dbHelper.authenticateUser(
        email: email,
        password: password,
      );
      if (user == null) {
        return 'Email atau kata sandi salah.';
      }

      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_sessionUserIdKey, user.id!);
      return null;
    } catch (e) {
      return 'Gagal masuk: $e';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    double initialBalance = 0.0,
  }) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final user = await _dbHelper.registerUser(
        name: name,
        email: email,
        password: password,
        initialBalance: initialBalance,
      );

      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_sessionUserIdKey, user.id!);
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> updateUserName(String name) async {
    final user = _currentUser;
    if (user?.id == null) return;

    await _dbHelper.updateUserName(user!.id!, name);
    _currentUser = user.copyWith(name: name.trim());
    notifyListeners();
  }

  Future<void> updateInitialBalance(double balance) async {
    final user = _currentUser;
    if (user?.id == null) return;

    await _dbHelper.updateUserInitialBalance(user!.id!, balance);
    _currentUser = user.copyWith(initialBalance: balance);
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionUserIdKey);
    notifyListeners();
  }
}
