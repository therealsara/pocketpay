import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/wallet_provider.dart';
import '../services/wallet_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/transaction_flow.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/form_page.dart';
import '../widgets/primary_button.dart';

class CashOutScreen extends StatefulWidget {
  const CashOutScreen({super.key});

  @override
  State<CashOutScreen> createState() => _CashOutScreenState();
}

class _CashOutScreenState extends State<CashOutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _agentCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _agentCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  double get _amount => double.tryParse(_amountCtrl.text.trim()) ?? 0;
  double get _fee => _amount > 0 ? WalletService.cashOutFee(_amount) : 0;

  String? _validateAgent(String? v) {
    final basic = Validators.phone(v);
    if (basic != null) return basic;
    final myPhone = context.read<WalletProvider>().user?.phone;
    if (v!.trim() == myPhone) return 'Enter the agent\'s number, not yours';
    return null;
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final agent = _agentCtrl.text.trim();
    final amount = _amount;
    final fee = _fee;

    TransactionFlow.run(
      context,
      type: TransactionType.cashOut,
      title: 'Cash Out from Agent',
      counterparty: agent,
      amount: amount,
      fee: fee,
      rows: [
        ConfirmRow('Agent Number', agent),
        ConfirmRow('Amount', Formatters.currency(amount)),
        ConfirmRow('Fee (1.85%)', Formatters.currency(fee)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Cash Out',
      formKey: _formKey,
      children: [
        CustomTextField(
          label: 'Agent Mobile Number',
          hint: '01XXXXXXXXX',
          controller: _agentCtrl,
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.storefront_rounded,
          maxLength: 11,
          textInputAction: TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: _validateAgent,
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
          onChanged: (_) => setState(() {}),
          validator: (v) => Validators.amount(v, min: 50, max: 25000),
        ),
        const SizedBox(height: 6),
        QuickAmounts(
          controller: _amountCtrl,
          amounts: const [500, 1000, 2000, 5000],
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 18),

        // Live fee summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              _line('Cash Out amount', Formatters.currency(_amount)),
              const SizedBox(height: 8),
              _line('Fee (1.85%)', Formatters.currency(_fee)),
              const Divider(height: 22, color: AppColors.border),
              _line('Total deducted', Formatters.currency(_amount + _fee),
                  bold: true),
            ],
          ),
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Continue', onPressed: _continue),
      ],
    );
  }

  Widget _line(String label, String value, {bool bold = false}) {
    return Row(
      children: [
        Text(label,
            style: TextStyle(
              color: bold ? AppColors.textMain : AppColors.textMuted,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              fontSize: 13.5,
            )),
        const Spacer(),
        Text(value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: bold ? 16 : 13.5,
              color: bold ? AppColors.primary : AppColors.textMain,
            )),
      ],
    );
  }
}