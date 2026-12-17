import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/account_model.dart';
import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/finance_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../utils/date_format.dart';
import '../../widgets/custom_text_field.dart';

class AddEditTransactionDialog extends StatefulWidget {
  final TransactionModel? transaction;
  final String initialType; // 'income' or 'expense'

  const AddEditTransactionDialog({
    super.key,
    this.transaction,
    this.initialType = 'expense',
  });

  @override
  State<AddEditTransactionDialog> createState() => _AddEditTransactionDialogState();
}

class _AddEditTransactionDialogState extends State<AddEditTransactionDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _noteController;

  late String _selectedType;
  CategoryModel? _selectedCategory;
  AccountModel? _selectedAccount;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    _selectedType = tx?.type ?? widget.initialType;
    if (_selectedType != 'income' && _selectedType != 'expense') {
      _selectedType = 'expense';
    }

    _titleController = TextEditingController(text: tx?.title ?? '');
    _amountController = TextEditingController(
      text: tx != null ? CurrencyFormat.formatInput(tx.amount) : '',
    );
    _noteController = TextEditingController(text: tx?.note ?? '');
    _selectedDate = tx?.date ?? DateTime.now();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initCategory();
      _initAccount();
    });
  }

  void _initCategory() {
    final finance = Provider.of<FinanceProvider>(context, listen: false);
    final list = finance.categories.where((c) => c.type == _selectedType).toList();

    if (widget.transaction != null) {
      final match = list
          .where((c) =>
              c.id == widget.transaction!.categoryId ||
              c.name.toLowerCase() == widget.transaction!.categoryName.toLowerCase())
          .toList();
      if (match.isNotEmpty) {
        setState(() => _selectedCategory = match.first);
      } else if (list.isNotEmpty) {
        setState(() => _selectedCategory = list.first);
      }
    } else if (list.isNotEmpty) {
      setState(() => _selectedCategory = list.first);
    }
  }

  void _initAccount() {
    final finance = Provider.of<FinanceProvider>(context, listen: false);
    final accounts = finance.accounts;
    if (accounts.isEmpty) return;

    if (widget.transaction != null && widget.transaction!.accountId != null) {
      final match = accounts.where((a) => a.id == widget.transaction!.accountId).toList();
      setState(() => _selectedAccount = match.isNotEmpty ? match.first : accounts.first);
    } else {
      setState(() => _selectedAccount = accounts.first);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      if (!mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          time?.hour ?? _selectedDate.hour,
          time?.minute ?? _selectedDate.minute,
        );
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih kategori transaksi!')),
      );
      return;
    }
    if (_selectedAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih rekening terlebih dahulu!')),
      );
      return;
    }

    final amount = CurrencyFormat.parseDouble(_amountController.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal transaksi harus lebih dari 0!')),
      );
      return;
    }

    final provider = Provider.of<FinanceProvider>(context, listen: false);

    final newTx = TransactionModel(
      id: widget.transaction?.id,
      title: _titleController.text.trim(),
      amount: amount,
      type: _selectedType,
      categoryId: _selectedCategory!.id,
      categoryName: _selectedCategory!.name,
      accountId: _selectedAccount!.id,
      accountName: _selectedAccount!.name,
      date: _selectedDate,
      note: _noteController.text.trim(),
    );

    if (widget.transaction == null) {
      provider.addTransaction(newTx);
    } else {
      provider.updateTransaction(newTx);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final finance = Provider.of<FinanceProvider>(context);
    final availableCategories = finance.categories.where((c) => c.type == _selectedType).toList();
    final availableAccounts = finance.accounts;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                        widget.transaction == null ? 'Tambah Transaksi' : 'Edit Transaksi',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Toggle Income / Expense
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBackground : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? Colors.white12 : AppColors.primaryLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedType = 'expense';
                              _initCategory();
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedType == 'expense' ? AppColors.expense : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Pengeluaran',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _selectedType == 'expense'
                                    ? Colors.white
                                    : (isDark ? Colors.white70 : AppColors.textPrimary),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedType = 'income';
                              _initCategory();
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedType == 'income' ? AppColors.income : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Pemasukan',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _selectedType == 'income'
                                    ? Colors.white
                                    : (isDark ? Colors.white70 : AppColors.textPrimary),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _titleController,
                  label: 'Nama Transaksi',
                  hint: 'contoh: Makan Siang, Gaji, dll.',
                  prefixIcon: Icons.edit_note,
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Judul wajib diisi' : null,
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: _amountController,
                  label: 'Nominal (Rp)',
                  hint: '0',
                  prefixIcon: Icons.attach_money,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [CurrencyTextFieldFormatter()],
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Nominal wajib diisi' : null,
                ),
                const SizedBox(height: 14),

                // Account (Rekening) Dropdown
                DropdownButtonFormField<AccountModel>(
                  value: availableAccounts.contains(_selectedAccount) ? _selectedAccount : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Rekening',
                    prefixIcon: const Icon(Icons.account_balance_rounded, color: AppColors.primary),
                    filled: true,
                    fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: isDark ? Colors.white12 : AppColors.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: isDark ? Colors.white12 : AppColors.borderLight),
                    ),
                  ),
                  items: availableAccounts.map((acc) {
                    return DropdownMenuItem<AccountModel>(
                      value: acc,
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.fromCodePoint(
                              acc.iconCode,
                              fallback: Icons.account_balance_rounded,
                            ),
                            color: Color(acc.colorValue),
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${acc.name} (${CurrencyFormat.formatCompact(acc.balance)})',
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedAccount = val),
                ),
                const SizedBox(height: 14),

                // Category Dropdown
                DropdownButtonFormField<CategoryModel>(
                  value: availableCategories.contains(_selectedCategory) ? _selectedCategory : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: const Icon(Icons.category_rounded, color: AppColors.primary),
                    filled: true,
                    fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: isDark ? Colors.white12 : AppColors.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: isDark ? Colors.white12 : AppColors.borderLight),
                    ),
                  ),
                  items: availableCategories.map((cat) {
                    return DropdownMenuItem<CategoryModel>(
                      value: cat,
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.fromCodePoint(cat.iconCode),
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
                  onChanged: (val) => setState(() => _selectedCategory = val),
                ),
                const SizedBox(height: 14),

                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(14),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Tanggal & Waktu',
                      prefixIcon: const Icon(Icons.calendar_today, color: AppColors.primary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      '${AppDateFormat.formatFull(_selectedDate)} - ${AppDateFormat.formatTime(_selectedDate)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: _noteController,
                  label: 'Catatan Opsional',
                  hint: 'Tambahkan keterangan tambahan...',
                  prefixIcon: Icons.notes,
                  maxLines: 2,
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedType == 'income' ? AppColors.income : AppColors.expense,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _save,
                  child: Text(
                    widget.transaction == null ? 'Simpan Transaksi' : 'Perbarui Transaksi',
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
