import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';
import '../utils/currency_format.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.validator,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: AppColors.primary) : null,
        filled: true,
        fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? Colors.white12 : AppColors.borderLight,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}

/// Formats numeric input dynamically with comma thousand separators (e.g. 1,000,000)
/// and optional up-to-2 decimal digits when [CurrencyFormat.showDecimals] is enabled.
class CurrencyTextFieldFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return TextEditingValue.empty;
    }

    final allowDecimals = CurrencyFormat.showDecimals;
    final allowedPattern = allowDecimals ? RegExp(r'[0-9.]') : RegExp(r'[0-9]');
    final cleaned = newValue.text
        .split('')
        .where((c) => allowedPattern.hasMatch(c))
        .join();

    if (cleaned.isEmpty) {
      return oldValue.text.isEmpty ? TextEditingValue.empty : oldValue;
    }

    final firstDot = allowDecimals ? cleaned.indexOf('.') : -1;
    final hasDot = firstDot != -1;
    final rawInt = hasDot ? cleaned.substring(0, firstDot) : cleaned;
    final rawFracAll = hasDot ? cleaned.substring(firstDot + 1).replaceAll('.', '') : '';
    final rawFrac = rawFracAll.length > 2 ? rawFracAll.substring(0, 2) : rawFracAll;

    final String normalizedInt;
    final int strippedZeros;
    if (rawInt.isEmpty && hasDot) {
      normalizedInt = '0';
      strippedZeros = 0;
    } else {
      normalizedInt = rawInt.replaceFirst(RegExp(r'^0+(?=.)'), '');
      strippedZeros = rawInt.length - normalizedInt.length;
    }

    final formattedInt = CurrencyFormat.formatDigitsWithCommas(normalizedInt);
    final formatted = hasDot ? '$formattedInt.$rawFrac' : formattedInt;

    final rawCursor = newValue.selection.extentOffset.clamp(0, newValue.text.length);
    final rawDotInNew = allowDecimals ? newValue.text.indexOf('.') : -1;

    int newOffset;
    if (hasDot && rawDotInNew != -1 && rawCursor > rawDotInNew) {
      final fracDigitsBefore = newValue.text
          .substring(rawDotInNew + 1, rawCursor)
          .replaceAll(RegExp(r'[^0-9]'), '')
          .length
          .clamp(0, rawFrac.length);
      newOffset = formattedInt.length + 1 + fracDigitsBefore;
    } else {
      final intDigitsBefore = newValue.text
          .substring(0, rawCursor)
          .replaceAll(RegExp(r'[^0-9]'), '')
          .length;
      final targetDigits = (intDigitsBefore - strippedZeros).clamp(0, normalizedInt.length);
      newOffset = 0;
      int seenDigits = 0;
      while (newOffset < formattedInt.length && seenDigits < targetDigits) {
        final code = formattedInt.codeUnitAt(newOffset);
        if (code >= 48 && code <= 57) {
          seenDigits++;
        }
        newOffset++;
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newOffset.clamp(0, formatted.length)),
    );
  }
}
