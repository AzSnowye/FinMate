import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/account_model.dart';
import '../../providers/finance_provider.dart';
import '../../utils/constants.dart';
import '../../utils/currency_format.dart';
import '../../widgets/custom_text_field.dart';

class AddEditAccountDialog extends StatefulWidget {
  final AccountModel? account;

  const AddEditAccountDialog({super.key, this.account});

  @override
  State<AddEditAccountDialog> createState() => _AddEditAccountDialogState();
}

class _AddEditAccountDialogState extends State<AddEditAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _balanceController;
  late String _type; // 'cash', 'bank', 'ewallet'

  static const List<Map<String, String>> _quickPresets = [
    {'name': 'BCA', 'type': 'bank'},
    {'name': 'BRI', 'type': 'bank'},
    {'name': 'DANA', 'type': 'ewallet'},
    {'name': 'GOPAY', 'type': 'ewallet'},
    {'name': 'JAGO', 'type': 'bank'},
    {'name': 'JENIUS', 'type': 'bank'},
    {'name': 'MANDIRI', 'type': 'bank'},
    {'name': 'OVO', 'type': 'ewallet'},
    {'name': 'UANG TUNAI', 'type': 'cash'},
  ];

  @override
  void initState() {
    super.initState();
    final acc = widget.account;
    _nameController = TextEditingController(text: acc?.name ?? '');
    _balanceController = TextEditingController(
      text: acc != null ? CurrencyFormat.formatInput(acc.balance) : '0',
    );
    _type = acc?.type ?? 'bank';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  IconData _iconForType(String type) {
    if (type == 'cash') return Icons.payments_rounded;
    if (type == 'ewallet') return Icons.account_balance_wallet_rounded;
    return Icons.account_balance_rounded;
  }

  Color _colorForType(String type) {
    if (type == 'cash') return AppColors.primary;
    if (type == 'ewallet') return const Color(0xFF0D9488);
    return AppColors.primaryDark;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final balance = CurrencyFormat.parseDouble(_balanceController.text);
    final provider = Provider.of<FinanceProvider>(context, listen: false);

    final account = AccountModel(
      id: widget.account?.id,
      name: _nameController.text.trim(),
      type: _type,
      balance: balance,
      iconCode: _iconForType(_type).codePoint,
      colorValue: _colorForType(_type).value,
    );

    if (widget.account == null) {
      provider.addAccount(account);
    } else {
      provider.updateAccount(account);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
                      widget.account == null ? 'Tambah Rekening' : 'Edit Rekening',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Type selector
                Row(
                  children: [
                    _typeChip('Tunai', 'cash', Icons.payments_rounded, isDark),
                    const SizedBox(width: 8),
                    _typeChip('Bank', 'bank', Icons.account_balance_rounded, isDark),
                    const SizedBox(width: 8),
                    _typeChip('E-Wallet', 'ewallet', Icons.account_balance_wallet_rounded, isDark),
                  ],
                ),
                const SizedBox(height: 14),

                if (widget.account == null) ...[
                  Text(
                    'Pilihan Cepat',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _quickPresets.map((preset) {
                      final pName = preset['name']!;
                      final pType = preset['type']!;
                      final isSel = _nameController.text.trim().toUpperCase() == pName;
                      return ChoiceChip(
                        label: Text(pName, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                        selected: isSel,
                        selectedColor: AppColors.primaryLight,
                        onSelected: (_) {
                          setState(() {
                            _nameController.text = pName;
                            _type = pType;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                ],

                CustomTextField(
                  controller: _nameController,
                  label: 'Nama Rekening',
                  hint: 'contoh: BCA, BRI, DANA, GOPAY, UANG TUNAI',
                  prefixIcon: Icons.account_balance_rounded,
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Nama rekening wajib diisi' : null,
                ),
                const SizedBox(height: 14),

                CustomTextField(
                  controller: _balanceController,
                  label: 'Saldo Rekening (Rp)',
                  hint: '0',
                  prefixIcon: Icons.attach_money,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [CurrencyTextFieldFormatter()],
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _save,
                  child: Text(
                    widget.account == null ? 'Simpan Rekening' : 'Perbarui Rekening',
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

  Widget _typeChip(String label, String value, IconData icon, bool isDark) {
    final selected = _type == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _type = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary
                : (isDark ? AppColors.darkBackground : AppColors.primarySoft),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : (isDark ? Colors.white12 : AppColors.primaryLight),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : (isDark ? AppColors.primaryLight : AppColors.primaryDark),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : (isDark ? Colors.white70 : AppColors.primaryDark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
