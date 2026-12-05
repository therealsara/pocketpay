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

class _BillType {
  final String name;
  final IconData icon;
  final List<String> providers;
  final String idLabel;
  final String idHint;
  final int idMin;
  final int idMax;

  const _BillType({
    required this.name,
    required this.icon,
    required this.providers,
    required this.idLabel,
    required this.idHint,
    required this.idMin,
    required this.idMax,
  });
}

class BillPaymentScreen extends StatefulWidget {
  const BillPaymentScreen({super.key});

  @override
  State<BillPaymentScreen> createState() => _BillPaymentScreenState();
}

class _BillPaymentScreenState extends State<BillPaymentScreen> {
  static const _bills = [
    _BillType(
      name: 'Electricity',
      icon: Icons.bolt_rounded,
      providers: ['DESCO', 'DPDC', 'NESCO', 'REB Palli Bidyut'],
      idLabel: 'Meter Number',
      idHint: '8 to 12 digit meter number',
      idMin: 8,
      idMax: 12,
    ),
    _BillType(
      name: 'Gas',
      icon: Icons.local_fire_department_rounded,
      providers: ['Titas Gas', 'Bakhrabad Gas', 'Jalalabad Gas'],
      idLabel: 'Customer Number',
      idHint: '8 to 10 digit customer number',
      idMin: 8,
      idMax: 10,
    ),
    _BillType(
      name: 'Water',
      icon: Icons.water_drop_rounded,
      providers: ['Dhaka WASA', 'Chattogram WASA', 'Khulna WASA'],
      idLabel: 'Bill Number',
      idHint: '6 to 10 digit bill number',
      idMin: 6,
      idMax: 10,
    ),
    _BillType(
      name: 'Internet',
      icon: Icons.wifi_rounded,
      providers: ['Link3', 'Carnival', 'Amber IT', 'Dot Internet'],
      idLabel: 'Subscriber ID',
      idHint: '5 to 10 digit subscriber ID',
      idMin: 5,
      idMax: 10,
    ),
  ];

  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  int _index = 0;
  late String _provider = _bills[0].providers.first;

  _BillType get _bill => _bills[_index];

  @override
  void dispose() {
    _idCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _selectBill(int i) {
    if (i == _index) return;
    setState(() {
      _index = i;
      _provider = _bills[i].providers.first;
      _idCtrl.clear();
      _amountCtrl.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _formKey.currentState?.reset();
    });
  }

  String? _validateId(String? v) {
    if (v == null || v.trim().isEmpty) return '${_bill.idLabel} is required';
    final len = v.trim().length;
    if (len < _bill.idMin || len > _bill.idMax) {
      return '${_bill.idLabel} must be ${_bill.idMin}-${_bill.idMax} digits';
    }
    return null;
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final id = _idCtrl.text.trim();
    final amount = double.parse(_amountCtrl.text.trim());

    TransactionFlow.run(
      context,
      type: TransactionType.billPayment,
      title: '${_bill.name} Bill - $_provider',
      counterparty: _provider,
      amount: amount,
      reference: '${_bill.idLabel}: $id',
      rows: [
        ConfirmRow('Bill Type', _bill.name),
        ConfirmRow('Provider', _provider),
        ConfirmRow(_bill.idLabel, id),
        ConfirmRow('Amount', Formatters.currency(amount)),
        const ConfirmRow('Service Charge', '৳0.00 (Free)'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Pay Bill',
      formKey: _formKey,
      children: [
        const Text('Select bill type',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Row(
          children: List.generate(_bills.length, (i) {
            final sel = i == _index;
            return Expanded(
              child: GestureDetector(
                onTap: () => _selectBill(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(right: i == _bills.length - 1 ? 0 : 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.primary : AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(_bills[i].icon,
                          color: sel ? Colors.white : AppColors.primary,
                          size: 26),
                      const SizedBox(height: 6),
                      Text(
                        _bills[i].name,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: sel ? Colors.white : AppColors.textMain,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 22),
        Text('${_bill.name} provider',
            style:
                const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _bill.providers.map((p) {
            final sel = p == _provider;
            return ChoiceChip(
              label: Text(p),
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
              onSelected: (_) => setState(() => _provider = p),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        CustomTextField(
          key: ValueKey('id_$_index'),
          label: _bill.idLabel,
          hint: _bill.idHint,
          controller: _idCtrl,
          keyboardType: TextInputType.number,
          prefixIcon: _bill.icon,
          maxLength: _bill.idMax,
          textInputAction: TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: _validateId,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          key: ValueKey('amount_$_index'),
          label: 'Bill Amount',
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
          amounts: const [500, 1000, 2000, 3000],
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Continue', onPressed: _continue),
      ],
    );
  }
}