import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final TransactionModel tx;
  const TransactionDetailsScreen({super.key, required this.tx});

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

  @override
  Widget build(BuildContext context) {
    final ok = tx.isSuccess;
    final gradient = ok
        ? AppColors.primaryGradient
        : const LinearGradient(
            colors: [Color(0xFFE86A6A), Color(0xFFDC4545), Color(0xFFB83232)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    final rows = <MapEntry<String, String>>[
      MapEntry('Type', tx.type.label),
      MapEntry(_partyLabel, tx.counterparty),
      MapEntry('Amount', Formatters.currency(tx.amount)),
      if (tx.fee > 0) MapEntry('Fee', Formatters.currency(tx.fee)),
      if (!tx.isCredit && tx.fee > 0)
        MapEntry('Total Debited', Formatters.currency(tx.totalAmount)),
      if (tx.reference != null) MapEntry('Reference', tx.reference!),
      MapEntry('Date', Formatters.date(tx.dateTime)),
      MapEntry('Time', Formatters.time(tx.dateTime)),
      if (ok) MapEntry('Balance After', Formatters.currency(tx.balanceAfter)),
      if (!ok)
        MapEntry('Failure Reason', tx.failureReason ?? 'Transaction failed'),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Transaction Details'),
        flexibleSpace: Container(decoration: BoxDecoration(gradient: gradient)),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ---------- Header ----------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 12, bottom: 32),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      tx.type.icon,
                      size: 34,
                      color: ok ? AppColors.primary : AppColors.error,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tx.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${tx.isCredit ? '+' : '-'}${Formatters.currency(tx.amount)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          ok ? 'Successful' : 'Failed',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Receipt card ----------
            Container(
              margin: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(22),
                boxShadow: AppTheme.softShadow,
              ),
              child: Column(
                children: [
                  // Transaction ID with copy
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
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
                  const Divider(height: 1, color: AppColors.border),
                  for (int i = 0; i < rows.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(rows[i].key,
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 13.5)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              rows[i].value,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: rows[i].key == 'Failure Reason'
                                    ? AppColors.error
                                    : AppColors.textMain,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (i != rows.length - 1)
                      const Divider(height: 1, color: AppColors.border),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}