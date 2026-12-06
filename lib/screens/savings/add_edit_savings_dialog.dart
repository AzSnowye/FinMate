import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/savings_goal_model.dart';
import '../../providers/finance_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../utils/date_format.dart';
import '../../widgets/custom_text_field.dart';

class AddEditSavingsDialog extends StatefulWidget {
  final SavingsGoalModel? savingsGoal;

  const AddEditSavingsDialog({super.key, this.savingsGoal});

  @override
  State<AddEditSavingsDialog> createState() => _AddEditSavingsDialogState();
}

class _AddEditSavingsDialogState extends State<AddEditSavingsDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _targetController;
  DateTime? _selectedTargetDate;
  late IconData _selectedIcon;
  late Color _selectedColor;

  @override
  void initState() {
    super.initState();
    final sg = widget.savingsGoal;
    _titleController = TextEditingController(text: sg?.title ?? '');
    _targetController = TextEditingController(
      text: sg != null ? CurrencyFormat.formatRupiah(sg.targetAmount, showSymbol: false) : '',
    );
    _selectedTargetDate = sg?.targetDate;
    _selectedIcon = sg != null
        ? IconData(sg.iconCode, fontFamily: 'MaterialIcons')
        : AppIcons.availableIcons.first;
    _selectedColor = sg != null ? Color(sg.colorValue) : AppIcons.availableColors.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedTargetDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedTargetDate = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final targetAmount = CurrencyFormat.parseDouble(_targetController.text);
    if (targetAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Target tabungan harus lebih dari 0!')),
      );
      return;
    }

    final provider = Provider.of<FinanceProvider>(context, listen: false);

    final goal = SavingsGoalModel(
      id: widget.savingsGoal?.id,
      title: _titleController.text.trim(),
      targetAmount: targetAmount,
      currentAmount: widget.savingsGoal?.currentAmount ?? 0.0,
      targetDate: _selectedTargetDate,
      iconCode: _selectedIcon.codePoint,
      colorValue: _selectedColor.value,
    );

    if (widget.savingsGoal == null) {
      provider.addSavingsGoal(goal);
    } else {
      provider.updateSavingsGoal(goal);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.savingsGoal == null ? 'Buat Target Tabungan' : 'Edit Target Tabungan',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _titleController,
                  label: 'Nama Tabungan',
                  hint: 'contoh: Tabungan Laptop, Dana Darurat',
                  prefixIcon: Icons.savings,
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _targetController,
                  label: 'Target Nominal (Rp)',
                  hint: '0',
                  prefixIcon: Icons.flag,
                  keyboardType: TextInputType.number,
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Target nominal wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(14),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Tenggat Waktu (Opsional)',
                      prefixIcon: const Icon(Icons.event, color: AppColors.primary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _selectedTargetDate != null
                                ? AppDateFormat.formatFull(_selectedTargetDate!)
                                : 'Pilih Tanggal Target',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: _selectedTargetDate != null ? null : Colors.grey,
                            ),
                          ),
                        ),
                        if (_selectedTargetDate != null)
                          GestureDetector(
                            onTap: () => setState(() => _selectedTargetDate = null),
                            child: const Icon(Icons.clear, size: 18, color: Colors.grey),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Pilih Warna & Ikon', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                // Color selector
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppIcons.availableColors.length,
                    itemBuilder: (context, index) {
                      final color = AppIcons.availableColors[index];
                      final isSelected = color.value == _selectedColor.value;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedColor = color),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                            boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 6)] : null,
                          ),
                          child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                // Icon selector
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppIcons.availableIcons.length,
                    itemBuilder: (context, index) {
                      final icon = AppIcons.availableIcons[index];
                      final isSelected = icon.codePoint == _selectedIcon.codePoint;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedIcon = icon),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected ? _selectedColor.withOpacity(0.2) : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: isSelected ? Border.all(color: _selectedColor, width: 2) : null,
                          ),
                          child: Icon(
                            icon,
                            color: isSelected ? _selectedColor : Colors.grey.shade700,
                            size: 20,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _save,
                  child: Text(
                    widget.savingsGoal == null ? 'Simpan Tabungan' : 'Perbarui Tabungan',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
