import 'package:intl/intl.dart';

class CurrencyFormat {
  static bool showDecimals = false;

  static String formatRupiah(double amount, {bool showSymbol = true, bool? includeDecimals}) {
    final useDecimals = includeDecimals ?? showDecimals;
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: showSymbol ? 'Rp ' : '',
      decimalDigits: useDecimals ? 2 : 0,
    );
    return formatter.format(amount);
  }

  static String formatCompact(double amount) {
    if (amount >= 1000000000) {
      return 'Rp ${(amount / 1000000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000000) {
      return 'Rp ${(amount / 1000000).toStringAsFixed(1)}jt';
    } else if (amount >= 1000) {
      return 'Rp ${(amount / 1000).toStringAsFixed(0)}rb';
    }
    return formatRupiah(amount);
  }

  /// Format number with comma thousand separators for numeric text fields (e.g. 1,000,000 or 1,000,000.00).
  static String formatInput(double amount, {bool? includeDecimals}) {
    final useDecimals = includeDecimals ?? showDecimals;
    final absAmount = amount.abs();
    if (!useDecimals) {
      return formatDigitsWithCommas(absAmount.round().toString());
    }
    final fixed = absAmount.toStringAsFixed(2);
    final parts = fixed.split('.');
    return '${formatDigitsWithCommas(parts[0])}.${parts[1]}';
  }

  /// Group a digit-only string into 3-digit comma-separated groups (e.g. 1000000 -> 1,000,000).
  static String formatDigitsWithCommas(String digits) {
    if (digits.isEmpty) return '';
    return digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }

  static double parseDouble(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9.]'), '');
    if (cleaned.isEmpty) return 0.0;
    final firstDot = cleaned.indexOf('.');
    if (firstDot == -1) {
      return double.tryParse(cleaned) ?? 0.0;
    }
    final intPart = cleaned.substring(0, firstDot);
    final fracPart = cleaned.substring(firstDot + 1).replaceAll('.', '');
    final normalized = fracPart.isEmpty ? intPart : '$intPart.$fracPart';
    return double.tryParse(normalized) ?? 0.0;
  }
}
