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

class _Operator {
  final String name;
  final Color color;
  const _Operator(this.name, this.color);
}

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({super.key});

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  static const _operators = [
    _Operator('Grameenphone', Color(0xFF2E9BD6)),
    _Operator('Robi', Color(0xFFE5322D)),
    _Operator('Banglalink', Color(0xFFF58220)),
    _Operator('Airtel', Color(0xFFD7263D)),
    _Operator('Teletalk', Color(0xFF2E9E5B)),
  ];

  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  _Operator _operator = _operators.first;
  bool _prepaid = true;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final phone = _phoneCtrl.text.trim();
    final amount = double.parse(_amountCtrl.text.trim());
    final kind = _prepaid ? 'Prepaid' : 'Postpaid';

    TransactionFlow.run(
      context,
      type: TransactionType.recharge,
      title: 'Recharge ${_operator.name} ($kind)',
      counterparty: phone,
      amount: amount,
      reference: '${_operator.name} $kind',
      rows: [
        ConfirmRow('Operator', _operator.name),
        ConfirmRow('Connection', kind),
        ConfirmRow('Mobile Number', phone),
        ConfirmRow('Amount', Formatters.currency(amount)),
        const ConfirmRow('Fee', '৳0.00 (Free)'),
      ],
    );
  }

  Widget _toggle(String label, bool value) {
    final selected = _prepaid == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _prepaid = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Mobile Recharge',
      formKey: _formKey,
      children: [
        const Text('Select operator',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _operators.map((op) {
            final sel = op == _operator;
            return ChoiceChip(
              avatar: CircleAvatar(
                radius: 11,
                backgroundColor: sel ? Colors.white : op.color,
                child: Text(
                  op.name[0],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: sel ? AppColors.primary : Colors.white,
                  ),
                ),
              ),
              label: Text(op.name),
              selected: sel,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              backgroundColor: Colors.white,
              side:
                  BorderSide(color: sel ? AppColors.primary : AppColors.border),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: sel ? Colors.white : AppColors.textMain,
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onSelected: (_) => setState(() => _operator = op),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        const Text('Connection type',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [_toggle('Prepaid', true), _toggle('Postpaid', false)]),
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: 'Mobile Number',
          hint: '01XXXXXXXXX',
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.phone_android_rounded,
          maxLength: 11,
          textInputAction: TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: Validators.phone,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Recharge Amount',
          hint: 'Enter amount',
          controller: _amountCtrl,
          keyboardType: TextInputType.number,
          prefixText: '৳ ',
          maxLength: 4,
          textInputAction: TextInputAction.done,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) => Validators.amount(v, min: 10, max: 1000),
        ),
        const SizedBox(height: 6),
        QuickAmounts(
          controller: _amountCtrl,
          amounts: const [20, 50, 100, 200, 500],
        ),
        const SizedBox(height: 8),
        const Text(
          'Recharge limit ৳10 – ৳1,000 per transaction',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Continue', onPressed: _continue),
      ],
    );
  }
}