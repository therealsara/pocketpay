import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/primary_button.dart';

class SuccessScreen extends StatelessWidget {
  final TransactionModel tx;
  const SuccessScreen({super.key, required this.tx});

  String get _partyLabel {
    switch (tx.type) {
      case TransactionType.sendMoney:
        return 'Recipient';
      case TransactionType.addMoney:
        return 'Source';
      case TransactionType.cashOut:
        return 'Agent';
      case TransactionType.recharge:
        return 'Mobile Number';
      case TransactionType.payment:
      case TransactionType.qrPayment:
        return 'Merchant';
      case TransactionType.billPayment:
        return 'Biller';
    }
  }

  void _done(BuildContext context) =>
      Navigator.popUntil(context, (route) => route.isFirst);

  @override
  Widget build(BuildContext context) {
    final rows = <MapEntry<String, String>>[
      MapEntry('Type', tx.type.label),
      MapEntry(_partyLabel, tx.counterparty),
      MapEntry('Amount', Formatters.currency(tx.amount)),
      if (tx.fee > 0) MapEntry('Fee', Formatters.currency(tx.fee)),
      if (!tx.isCredit && tx.fee > 0)
        MapEntry('Total Debited', Formatters.currency(tx.totalAmount)),
      if (tx.reference != null) MapEntry('Reference', tx.reference!),
      MapEntry('Date & Time', Formatters.dateTime(tx.dateTime)),
      MapEntry('New Balance', Formatters.currency(tx.balanceAfter)),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _done(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          child: Column(
            children: [
              // ---------- Header ----------
              Container(
                width: double.infinity,
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 36,
                  bottom: 34,
                ),
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(36)),
                ),
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (_, v, child) =>
                          Transform.scale(scale: v, child: child),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check_rounded,
                            size: 54, color: AppColors.success),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Transaction Successful',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      Formatters.currency(tx.amount),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),

              // ---------- Receipt ----------
              Container(
                margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: AppTheme.softShadow,
                ),
                child: Column(
                  children: [
                    for (final r in rows) _Row(label: r.key, value: r.value),
                    // Transaction ID with copy button
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Row(
                        children: [
                          const Text('Transaction ID',
                              style: TextStyle(
                                  color: AppColors.textMuted, fontSize: 13.5)),
                          const Spacer(),
                          Text(tx.id,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13.5)),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: tx.id));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Transaction ID copied')),
                              );
                            },
                            child: const Icon(Icons.copy_rounded,
                                size: 17, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                child: PrimaryButton(
                  label: 'Done',
                  onPressed: () => _done(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 13.5)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }
}