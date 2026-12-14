import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/currency_format.dart';

class SettingsProvider with ChangeNotifier {
  static const String _showDecimalsKey = 'show_decimals';
  static const String _onboardingCompletedKey = 'onboarding_completed';

  bool _isInitialized = false;
  bool _showDecimals = false;
  bool _hasSeenOnboarding = false;

  bool get isInitialized => _isInitialized;
  bool get showDecimals => _showDecimals;
  bool get hasSeenOnboarding => _hasSeenOnboarding;

  SettingsProvider() {
    CurrencyFormat.showDecimals = _showDecimals;
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _showDecimals = prefs.getBool(_showDecimalsKey) ?? false;
      _hasSeenOnboarding = prefs.getBool(_onboardingCompletedKey) ?? false;
      CurrencyFormat.showDecimals = _showDecimals;
    } catch (e) {
      debugPrint('Error loading settings: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> setShowDecimals(bool enabled) async {
    _showDecimals = enabled;
    CurrencyFormat.showDecimals = enabled;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showDecimalsKey, enabled);
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompletedKey, true);
  }
}
