import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/transaction_flow.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/form_page.dart';
import '../widgets/primary_button.dart';

class _Method {
  final String name;
  final IconData icon;
  final bool isCard;
  const _Method(this.name, this.icon, this.isCard);
}

class AddMoneyScreen extends StatefulWidget {
  const AddMoneyScreen({super.key});

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  static const _banks = [
    _Method('City Bank', Icons.account_balance_rounded, false),
    _Method('Dutch-Bangla Bank', Icons.account_balance_rounded, false),
    _Method('BRAC Bank', Icons.account_balance_rounded, false),
    _Method('Islami Bank', Icons.account_balance_rounded, false),
  ];
  static const _cards = [
    _Method('Visa Card', Icons.credit_card_rounded, true),
    _Method('Mastercard', Icons.credit_card_rounded, true),
  ];

  final _formKey = GlobalKey<FormState>();
  final _numberCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  _Method _selected = _banks.first;

  @override
  void dispose() {
    _numberCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  String? _validateNumber(String? v) {
    final label = _selected.isCard ? 'Card number' : 'Account number';
    if (v == null || v.trim().isEmpty) return '$label is required';
    final len = v.trim().length;
    if (_selected.isCard && len != 16) return 'Card number must be 16 digits';
    if (!_selected.isCard && (len < 8 || len > 16)) {
      return 'Account number must be 8-16 digits';
    }
    return null;
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountCtrl.text.trim());
    final number = _numberCtrl.text.trim();
    final last4 = number.substring(number.length - 4);

    TransactionFlow.run(
      context,
      type: TransactionType.addMoney,
      title: 'Add Money from ${_selected.name}',
      counterparty: _selected.name,
      amount: amount,
      reference: '${_selected.isCard ? 'Card' : 'A/C'} ending $last4',
      rows: [
        ConfirmRow('Source', _selected.name),
        ConfirmRow(_selected.isCard ? 'Card' : 'Account', '•••• $last4'),
        ConfirmRow('Amount', Formatters.currency(amount)),
        const ConfirmRow('Fee', '৳0.00 (Free)'),
      ],
    );
  }

  Widget _chips(String heading, List<_Method> methods) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading,
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: methods.map((m) {
            final sel = m == _selected;
            return ChoiceChip(
              avatar: Icon(m.icon,
                  size: 18, color: sel ? Colors.white : AppColors.primary),
              label: Text(m.name),
              selected: sel,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              backgroundColor: Colors.white,
              side: BorderSide(
                  color: sel ? AppColors.primary : AppColors.border),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: sel ? Colors.white : AppColors.textMain,
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onSelected: (_) => setState(() {
                _selected = m;
                _numberCtrl.clear();
              }),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Add Money',
      formKey: _formKey,
      children: [
        const Text('Select payment method',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        _chips('BANK', _banks),
        const SizedBox(height: 14),
        _chips('CARD', _cards),
        const SizedBox(height: 20),
        CustomTextField(
          key: ValueKey(_selected.isCard),
          label: _selected.isCard ? 'Card Number' : 'Account Number',
          hint: _selected.isCard ? '16-digit card number' : 'Your account number',
          controller: _numberCtrl,
          keyboardType: TextInputType.number,
          prefixIcon:
              _selected.isCard ? Icons.credit_card_rounded : Icons.numbers_rounded,
          maxLength: 16,
          textInputAction: TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: _validateNumber,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Amount',
          hint: 'Enter amount',
          controller: _amountCtrl,
          keyboardType: TextInputType.number,
          prefixText: '৳ ',
          maxLength: 6,
          textInputAction: TextInputAction.done,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) => Validators.amount(v, min: 50, max: 50000),
        ),
        const SizedBox(height: 6),
        QuickAmounts(
          controller: _amountCtrl,
          amounts: const [1000, 2000, 5000, 10000],
        ),
        const SizedBox(height: 8),
        const Text(
          'Add Money is free  •  Limit ৳50,000 per transaction',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Continue', onPressed: _continue),
      ],
    );
  }
}