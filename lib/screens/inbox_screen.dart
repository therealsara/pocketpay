import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/wallet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  String _message(TransactionModel t) {
    final amt = Formatters.currency(t.amount);

    if (!t.isSuccess) {
      return 'Your ${t.type.label} of $amt failed. '
          '${t.failureReason ?? 'Please try again.'}';
    }

    String head;
    switch (t.type) {
      case TransactionType.sendMoney:
        head = 'You have sent $amt to ${t.counterparty}.';
        break;
      case TransactionType.addMoney:
        head = 'You have added $amt to your wallet from ${t.counterparty}.';
        break;
      case TransactionType.cashOut:
        head = 'Cash Out of $amt successful. '
            'Fee ${Formatters.currency(t.fee)}.';
        break;
      case TransactionType.recharge:
        head = 'Recharge of $amt successful for ${t.counterparty}.';
        break;
      case TransactionType.payment:
        head = 'You have paid $amt to ${t.counterparty}.';
        break;
      case TransactionType.billPayment:
        head = 'Bill payment of $amt successful (${t.counterparty}).';
        break;
      case TransactionType.qrPayment:
        head = 'QR payment of $amt to ${t.counterparty} successful.';
        break;
    }
    return '$head Balance ${Formatters.currency(t.balanceAfter)}. '
        'TrxID ${t.id}.';
  }

  @override
  Widget build(BuildContext context) {
    final txs = context.watch<WalletProvider>().transactions;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Inbox'),
        automaticallyImplyLeading: false,
      ),
      body: txs.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notifications_none_rounded,
                      size: 64, color: AppColors.secondary),
                  SizedBox(height: 12),
                  Text('No notifications yet',
                      style: TextStyle(color: AppColors.textMuted)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              itemCount: txs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final t = txs[i];
                final color = !t.isSuccess
                    ? AppColors.error
                    : (t.isCredit ? AppColors.success : AppColors.primary);
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: AppTheme.softShadow,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(t.type.icon, color: color, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t.isSuccess
                                        ? t.type.label
                                        : '${t.type.label} Failed',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: t.isSuccess
                                          ? AppColors.textMain
                                          : AppColors.error,
                                    ),
                                  ),
                                ),
                                Text(
                                  Formatters.time(t.dateTime),
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              _message(t),
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.45,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              Formatters.date(t.dateTime),
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.secondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}