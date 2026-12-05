import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/wallet_provider.dart';
import '../utils/formatters.dart';
import '../utils/transaction_flow.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/form_page.dart';
import '../widgets/primary_button.dart';

class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _refCtrl = TextEditingController();

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _amountCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  String? _validateRecipient(String? v) {
    final basic = Validators.phone(v);
    if (basic != null) return basic;
    final myPhone = context.read<WalletProvider>().user?.phone;
    if (v!.trim() == myPhone) return 'You cannot send money to yourself';
    return null;
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final phone = _phoneCtrl.text.trim();
    final amount = double.parse(_amountCtrl.text.trim());
    final ref = _refCtrl.text.trim();

    TransactionFlow.run(
      context,
      type: TransactionType.sendMoney,
      title: 'Send Money to $phone',
      counterparty: phone,
      amount: amount,
      reference: ref.isEmpty ? null : ref,
      rows: [
        ConfirmRow('Recipient', phone),
        ConfirmRow('Amount', Formatters.currency(amount)),
        const ConfirmRow('Fee', '৳0.00 (Free)'),
        if (ref.isNotEmpty) ConfirmRow('Reference', ref),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Send Money',
      formKey: _formKey,
      children: [
        CustomTextField(
          label: 'Recipient Mobile Number',
          hint: '01XXXXXXXXX',
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.person_rounded,
          maxLength: 11,
          textInputAction: TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: _validateRecipient,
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
          hint: 'e.g. Rent, Lunch',
          controller: _refCtrl,
          prefixIcon: Icons.edit_note_rounded,
          maxLength: 30,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 8),
        const Text(
          'Send Money is free  •  Limit ৳25,000 per transaction',
          style: TextStyle(fontSize: 12, color: Color(0xFF7A7385)),
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Continue', onPressed: _continue),
      ],
    );
  }
}