import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/debt_model.dart';
import '../../providers/finance_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../utils/date_format.dart';
import '../../widgets/custom_text_field.dart';

class AddEditDebtDialog extends StatefulWidget {
  final DebtModel? debt;
  final String initialType; // 'payable' or 'receivable'

  const AddEditDebtDialog({
    super.key,
    this.debt,
    this.initialType = 'payable',
  });

  @override
  State<AddEditDebtDialog> createState() => _AddEditDebtDialogState();
}

class _AddEditDebtDialogState extends State<AddEditDebtDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _personController;
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _noteController;

  late String _type;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    final d = widget.debt;
    _type = d?.type ?? widget.initialType;
    _personController = TextEditingController(text: d?.personName ?? '');
    _titleController = TextEditingController(text: d?.title ?? '');
    _amountController = TextEditingController(
      text: d != null ? CurrencyFormat.formatInput(d.amount) : '',
    );
    _noteController = TextEditingController(text: d?.note ?? '');
    _dueDate = d?.dueDate;
  }

  @override
  void dispose() {
    _personController.dispose();
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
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
      setState(() => _dueDate = picked);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final amount = CurrencyFormat.parseDouble(_amountController.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal hutang harus lebih dari 0!')),
      );
      return;
    }

    final provider = Provider.of<FinanceProvider>(context, listen: false);
    final existing = widget.debt;
    final paid = existing?.paidAmount ?? 0.0;

    final debt = DebtModel(
      id: existing?.id,
      personName: _personController.text.trim(),
      title: _titleController.text.trim(),
      amount: amount,
      paidAmount: paid > amount ? amount : paid,
      type: _type,
      dueDate: _dueDate,
      isPaid: paid >= amount,
      note: _noteController.text.trim(),
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    if (existing == null) {
      provider.addDebt(debt);
    } else {
      provider.updateDebt(debt);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPayable = _type == 'payable';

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
                    Text(
                      widget.debt == null ? 'Catat Hutang / Piutang' : 'Edit Hutang / Piutang',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Toggle Payable vs Receivable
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
                          onTap: () => setState(() => _type = 'payable'),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isPayable ? AppColors.expense : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Hutang Saya',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                                color: isPayable
                                    ? Colors.white
                                    : (isDark ? Colors.white70 : AppColors.textPrimary),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _type = 'receivable'),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: !isPayable ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Piutang (Orang)',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                                color: !isPayable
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
                  controller: _personController,
                  label: isPayable ? 'Berhutang Kepada' : 'Nama Peminjam',
                  hint: 'contoh: Raka, Bank, Andi',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: _titleController,
                  label: 'Keterangan',
                  hint: 'contoh: Cicilan Laptop, Talangan Tiket',
                  prefixIcon: Icons.edit_note_rounded,
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Keterangan wajib diisi' : null,
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: _amountController,
                  label: 'Total Nominal (Rp)',
                  hint: '0',
                  prefixIcon: Icons.attach_money,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [CurrencyTextFieldFormatter()],
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Nominal wajib diisi' : null,
                ),
                const SizedBox(height: 14),

                InkWell(
                  onTap: _pickDueDate,
                  borderRadius: BorderRadius.circular(14),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Jatuh Tempo (Opsional)',
                      prefixIcon: const Icon(Icons.event_rounded, color: AppColors.primary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _dueDate != null ? AppDateFormat.formatFull(_dueDate!) : 'Pilih Tanggal Jatuh Tempo',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: _dueDate != null ? null : AppColors.textSecondary,
                          ),
                        ),
                        if (_dueDate != null)
                          GestureDetector(
                            onTap: () => setState(() => _dueDate = null),
                            child: const Icon(Icons.clear, size: 18, color: AppColors.textSecondary),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: _noteController,
                  label: 'Catatan Opsional',
                  hint: 'Tambahkan catatan...',
                  prefixIcon: Icons.notes,
                  maxLines: 2,
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPayable ? AppColors.expense : AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _save,
                  child: Text(
                    widget.debt == null ? 'Simpan' : 'Perbarui',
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
