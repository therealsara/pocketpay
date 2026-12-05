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

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const _merchants = [
    'Agora Superstore',
    'City Pharmacy',
    'Fresh Bakery',
    'Metro Cafe',
    'Book Corner',
  ];

  final _formKey = GlobalKey<FormState>();
  final _merchantCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _refCtrl = TextEditingController();

  @override
  void dispose() {
    _merchantCtrl.dispose();
    _amountCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  String? _validateMerchant(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Merchant name or number is required';
    }
    if (v.trim().length < 3) return 'Enter at least 3 characters';
    return null;
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final merchant = _merchantCtrl.text.trim();
    final amount = double.parse(_amountCtrl.text.trim());
    final ref = _refCtrl.text.trim();

    TransactionFlow.run(
      context,
      type: TransactionType.payment,
      title: 'Payment to $merchant',
      counterparty: merchant,
      amount: amount,
      reference: ref.isEmpty ? null : ref,
      rows: [
        ConfirmRow('Merchant', merchant),
        ConfirmRow('Amount', Formatters.currency(amount)),
        const ConfirmRow('Fee', '৳0.00 (Free)'),
        if (ref.isNotEmpty) ConfirmRow('Reference', ref),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Payment',
      formKey: _formKey,
      children: [
        CustomTextField(
          label: 'Merchant Name or Number',
          hint: 'e.g. Agora Superstore or 01XXXXXXXXX',
          controller: _merchantCtrl,
          prefixIcon: Icons.storefront_rounded,
          maxLength: 40,
          textInputAction: TextInputAction.next,
          validator: _validateMerchant,
        ),
        const SizedBox(height: 4),
        const Text('Popular merchants',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: _merchants
              .map((m) => ActionChip(
                    label: Text(m),
                    labelStyle: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5),
                    backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    onPressed: () => setState(() => _merchantCtrl.text = m),
                  ))
              .toList(),
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Amount',
          hint: 'Enter amount',
          controller: _amountCtrl,
          keyboardType: TextInputType.number,
          prefixText: '৳ ',
          maxLength: 6,
          textInputAction: TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) => Validators.amount(v, min: 10, max: 25000),
        ),
        const SizedBox(height: 6),
        QuickAmounts(controller: _amountCtrl),
        const SizedBox(height: 14),
        CustomTextField(
          label: 'Reference (optional)',
          hint: 'e.g. Invoice number',
          controller: _refCtrl,
          prefixIcon: Icons.edit_note_rounded,
          maxLength: 30,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Continue', onPressed: _continue),
      ],
    );
  }
}