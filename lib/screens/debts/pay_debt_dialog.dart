import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/account_model.dart';
import '../../models/debt_model.dart';
import '../../providers/finance_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../widgets/custom_text_field.dart';

class PayDebtDialog extends StatefulWidget {
  final DebtModel debt;

  const PayDebtDialog({super.key, required this.debt});

  @override
  State<PayDebtDialog> createState() => _PayDebtDialogState();
}

class _PayDebtDialogState extends State<PayDebtDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  AccountModel? _selectedAccount;
  bool _recordToTransaction = true;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: CurrencyFormat.formatInput(widget.debt.remainingAmount),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accounts = Provider.of<FinanceProvider>(context, listen: false).accounts;
      if (accounts.isNotEmpty) {
        setState(() => _selectedAccount = accounts.first);
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final amount = CurrencyFormat.parseDouble(_amountController.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal pembayaran harus lebih dari 0!')),
      );
      return;
    }

    final finance = Provider.of<FinanceProvider>(context, listen: false);
    finance.recordDebtPayment(
      debt: widget.debt,
      paymentAmount: amount,
      account: _recordToTransaction ? _selectedAccount : null,
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = Provider.of<FinanceProvider>(context).accounts;
    final isPayable = widget.debt.type == 'payable';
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
                    Text(
                      isPayable ? 'Bayar Hutang' : 'Terima Pembayaran',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                Text(
                  '${widget.debt.personName} • ${widget.debt.title}',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Sisa: ${CurrencyFormat.formatRupiah(widget.debt.remainingAmount)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isPayable ? AppColors.expense : AppColors.income,
                  ),
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _amountController,
                  label: 'Nominal Pembayaran (Rp)',
                  prefixIcon: Icons.payments_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [CurrencyTextFieldFormatter()],
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Nominal wajib diisi' : null,
                ),
                const SizedBox(height: 12),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primary,
                  title: const Text('Catat ke Transaksi & Rekening', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    isPayable
                        ? 'Otomatis kurangi saldo rekening'
                        : 'Otomatis tambah saldo rekening',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  value: _recordToTransaction,
                  onChanged: (val) => setState(() => _recordToTransaction = val),
                ),

                if (_recordToTransaction && accounts.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<AccountModel>(
                    value: accounts.contains(_selectedAccount) ? _selectedAccount : null,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Pilih Rekening',
                      prefixIcon: const Icon(Icons.account_balance_rounded, color: AppColors.primary),
                      filled: true,
                      fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: isDark ? Colors.white12 : AppColors.borderLight),
                      ),
                    ),
                    items: accounts.map((acc) {
                      return DropdownMenuItem<AccountModel>(
                        value: acc,
                        child: Text(
                          '${acc.name} (${CurrencyFormat.formatCompact(acc.balance)})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedAccount = val),
                  ),
                ],
                const SizedBox(height: 20),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _submit,
                  child: const Text(
                    'Konfirmasi Pembayaran',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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
