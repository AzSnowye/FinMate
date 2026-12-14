import 'package:flutter/material.dart';
import '../utils/constants.dart';

class QuickActionButton extends StatelessWidget {
  final VoidCallback onAddIncome;
  final VoidCallback onAddExpense;
  final VoidCallback onAddSavings;

  const QuickActionButton({
    super.key,
    required this.onAddIncome,
    required this.onAddExpense,
    required this.onAddSavings,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildItem(
            context: context,
            label: 'Pemasukan',
            icon: Icons.add_circle_rounded,
            color: AppColors.income,
            bgTint: AppColors.incomeLight,
            onTap: onAddIncome,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildItem(
            context: context,
            label: 'Pengeluaran',
            icon: Icons.remove_circle_rounded,
            color: AppColors.expense,
            bgTint: AppColors.expenseLight,
            onTap: onAddExpense,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildItem(
            context: context,
            label: 'Tabungan',
            icon: Icons.savings_rounded,
            color: AppColors.primaryDark,
            bgTint: AppColors.primaryLight,
            onTap: onAddSavings,
          ),
        ),
      ],
    );
  }

  Widget _buildItem({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color color,
    required Color bgTint,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.08) : AppColors.borderLight,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : AppColors.primaryDark.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? color.withOpacity(0.18) : bgTint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white.withOpacity(0.87) : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
