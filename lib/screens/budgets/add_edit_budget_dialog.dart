import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/budget_model.dart';
import '../../models/category_model.dart';
import '../../providers/finance_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../widgets/custom_text_field.dart';

class AddEditBudgetDialog extends StatefulWidget {
  final BudgetModel? budget;

  const AddEditBudgetDialog({super.key, this.budget});

  @override
  State<AddEditBudgetDialog> createState() => _AddEditBudgetDialogState();
}

class _AddEditBudgetDialogState extends State<AddEditBudgetDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _targetController;
  CategoryModel? _selectedCategory;
  String _selectedPeriod = 'monthly';

  @override
  void initState() {
    super.initState();
    final b = widget.budget;
    _targetController = TextEditingController(
      text: b != null ? CurrencyFormat.formatRupiah(b.targetAmount, showSymbol: false) : '',
    );
    _selectedPeriod = b?.period ?? 'monthly';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final finance = Provider.of<FinanceProvider>(context, listen: false);
      final expenseCategories = finance.categories.where((c) => c.type == 'expense').toList();

      if (b != null) {
        final found = expenseCategories.where((c) => c.id == b.categoryId || c.name.toLowerCase() == b.categoryName.toLowerCase()).toList();
        if (found.isNotEmpty) {
          setState(() => _selectedCategory = found.first);
        } else if (expenseCategories.isNotEmpty) {
          setState(() => _selectedCategory = expenseCategories.first);
        }
      } else if (expenseCategories.isNotEmpty) {
        setState(() => _selectedCategory = expenseCategories.first);
      }
    });
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori untuk anggaran ini!')),
      );
      return;
    }

    final targetAmount = CurrencyFormat.parseDouble(_targetController.text);
    if (targetAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Target anggaran harus lebih dari 0!')),
      );
      return;
    }

    final provider = Provider.of<FinanceProvider>(context, listen: false);

    final budget = BudgetModel(
      id: widget.budget?.id,
      categoryId: _selectedCategory!.id!,
      categoryName: _selectedCategory!.name,
      targetAmount: targetAmount,
      period: _selectedPeriod,
      iconCode: _selectedCategory!.iconCode,
      colorValue: _selectedCategory!.colorValue,
    );

    if (widget.budget == null) {
      provider.addBudget(budget);
    } else {
      provider.updateBudget(budget);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final finance = Provider.of<FinanceProvider>(context);
    final expenseCategories = finance.categories.where((c) => c.type == 'expense').toList();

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
                        widget.budget == null ? 'Buat Anggaran Baru' : 'Edit Anggaran',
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
                DropdownButtonFormField<CategoryModel>(
                  value: expenseCategories.contains(_selectedCategory) ? _selectedCategory : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Kategori Pengeluaran',
                    prefixIcon: const Icon(Icons.category, color: AppColors.primary),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  items: expenseCategories.map((cat) {
                    return DropdownMenuItem<CategoryModel>(
                      value: cat,
                      child: Row(
                        children: [
                          Icon(
                            IconData(cat.iconCode, fontFamily: 'MaterialIcons'),
                            color: Color(cat.colorValue),
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              cat.name,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() => _selectedCategory = val);
                  },
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _targetController,
                  label: 'Batas Anggaran (Rp)',
                  hint: '0',
                  prefixIcon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Batas anggaran wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _selectedPeriod,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Periode Anggaran',
                    prefixIcon: const Icon(Icons.timer, color: AppColors.primary),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('Harian')),
                    DropdownMenuItem(value: 'weekly', child: Text('Mingguan')),
                    DropdownMenuItem(value: 'monthly', child: Text('Bulanan')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedPeriod = val);
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _save,
                  child: Text(
                    widget.budget == null ? 'Simpan Anggaran' : 'Perbarui Anggaran',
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
