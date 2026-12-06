import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/savings_goal_model.dart';
import '../../providers/finance_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../widgets/custom_text_field.dart';

class DepositWithdrawSavingsDialog extends StatefulWidget {
  final SavingsGoalModel goal;
  final String initialType; // 'deposit' or 'withdraw'

  const DepositWithdrawSavingsDialog({
    super.key,
    required this.goal,
    this.initialType = 'deposit',
  });

  @override
  State<DepositWithdrawSavingsDialog> createState() => _DepositWithdrawSavingsDialogState();
}

class _DepositWithdrawSavingsDialogState extends State<DepositWithdrawSavingsDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _amountController;
  late TextEditingController _noteController;
  late String _type;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _noteController = TextEditingController();
    _type = widget.initialType;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final amount = CurrencyFormat.parseDouble(_amountController.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal harus lebih dari 0!')),
      );
      return;
    }

    if (_type == 'withdraw' && amount > widget.goal.currentAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Penarikan melebihi saldo tabungan (${CurrencyFormat.formatRupiah(widget.goal.currentAmount)})',
          ),
        ),
      );
      return;
    }

    final provider = Provider.of<FinanceProvider>(context, listen: false);

    provider.depositOrWithdrawSavings(
      goal: widget.goal,
      amount: amount,
      type: _type,
      note: _noteController.text.trim(),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDeposit = _type == 'deposit';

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
                      isDeposit ? 'Setor ke Tabungan' : 'Tarik dari Tabungan',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                Text(
                  widget.goal.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(widget.goal.colorValue),
                  ),
                ),
                const SizedBox(height: 16),
                // Toggle Deposit vs Withdraw
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _type = 'deposit'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isDeposit ? AppColors.savings : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Setor Uang',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isDeposit ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _type = 'withdraw'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: !isDeposit ? AppColors.expense : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Tarik Uang',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: !isDeposit ? Colors.white : Colors.black87,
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
                  controller: _amountController,
                  label: 'Nominal (Rp)',
                  hint: '0',
                  prefixIcon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Nominal wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _noteController,
                  label: 'Catatan / Keterangan',
                  hint: isDeposit ? 'contoh: Setoran bulanan' : 'contoh: Keperluan mendadak',
                  prefixIcon: Icons.notes,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDeposit ? AppColors.savings : AppColors.expense,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _submit,
                  child: Text(
                    isDeposit ? 'Proses Setor Dana' : 'Proses Tarik Dana',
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
