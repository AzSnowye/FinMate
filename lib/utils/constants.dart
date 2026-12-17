import 'package:flutter/material.dart';

class AppColors {
  // Core Modern Green Fintech Palette
  static const Color primary = Color(0xFF10B981); // Emerald Green
  static const Color primaryDark = Color(0xFF047857); // Dark Green
  static const Color primaryLight = Color(0xFFD1FAE5); // Light Green
  static const Color primarySoft = Color(0xFFECFDF5); // Soft Mint Surface
  static const Color accent = Color(0xFF059669); // Deep Emerald Accent

  // Semantic Financial Colors
  static const Color income = Color(0xFF16A34A); // Income Green
  static const Color incomeLight = Color(0xFFDCFCE7);
  static const Color expense = Color(0xFFEF4444); // Expense Red
  static const Color expenseLight = Color(0xFFFEE2E2);
  static const Color savings = Color(0xFF059669); // Emerald Savings
  static const Color budget = Color(0xFF047857); // Dark Green Budget

  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color danger = Color(0xFFDC2626); // Red

  // Surfaces & Text
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color darkBackground = Color(0xFF0B1310);

  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color darkCard = Color(0xFF13221C);

  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF047857), Color(0xFF059669), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGreenGradient = LinearGradient(
    colors: [Color(0xFFECFDF5), Color(0xFFF8FAFC)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppIcons {
  static const List<IconData> availableIcons = [
    Icons.fastfood,
    Icons.directions_bus,
    Icons.school,
    Icons.movie,
    Icons.shopping_bag,
    Icons.receipt_long,
    Icons.local_hospital,
    Icons.work,
    Icons.card_giftcard,
    Icons.attach_money,
    Icons.laptop,
    Icons.phone_android,
    Icons.beach_access,
    Icons.house,
    Icons.fitness_center,
    Icons.flight,
    Icons.pets,
    Icons.sports_esports,
    Icons.drive_eta,
    Icons.savings,
  ];

  static const List<IconData> _accountIcons = [
    Icons.payments_rounded,
    Icons.account_balance_rounded,
    Icons.account_balance_wallet_rounded,
  ];

  /// Resolve a stored icon codePoint using constant [Icons] instances so
  /// Flutter release builds can tree-shake MaterialIcons cleanly.
  static IconData fromCodePoint(int codePoint, {IconData fallback = Icons.category_rounded}) {
    for (final icon in availableIcons) {
      if (icon.codePoint == codePoint) return icon;
    }
    for (final icon in _accountIcons) {
      if (icon.codePoint == codePoint) return icon;
    }
    return fallback;
  }

  static const List<Color> availableColors = [
    Color(0xFF10B981), // Emerald Green
    Color(0xFF047857), // Dark Green
    Color(0xFF16A34A), // Fresh Green
    Color(0xFF0D9488), // Teal Green
    Color(0xFF34D399), // Mint Green
    Color(0xFF65A30D), // Olive Lime
    Color(0xFFF59E0B), // Warm Amber
    Color(0xFFEF4444), // Coral Red
  ];
}
