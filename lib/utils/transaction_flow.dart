import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/wallet_provider.dart';
import '../screens/success_screen.dart';
import '../services/wallet_service.dart';
import '../theme/app_theme.dart';
import '../widgets/pin_sheet.dart';
import '../widgets/primary_button.dart';
import 'formatters.dart';

/// One line in the confirmation sheet (label on the left, value on the right).
class ConfirmRow {
  final String label;
  final String value;
  const ConfirmRow(this.label, this.value);
}

class TransactionFlow {
  static Future<void> run(
    BuildContext context, {
    required TransactionType type,
    required String title,
    required String counterparty,
    required double amount,
    double fee = 0,
    String? reference,
    required List<ConfirmRow> rows,
  }) async {
    // 1) Confirmation sheet
    final confirmed = await _showConfirm(context, type, rows, amount, fee);
    if (confirmed != true || !context.mounted) return;

    // 2) PIN
    final pinOk = await PinSheet.show(context);
    if (!pinOk || !context.mounted) return;

    // 3) Run the transaction
    final wallet = context.read<WalletProvider>();
    try {
      final tx = await wallet.makeTransaction(
        type: type,
        title: title,
        counterparty: counterparty,
        amount: amount,
        fee: fee,
        reference: reference,
      );
      if (!context.mounted) return;

      // 4) Success screen (replaces the form screen)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => SuccessScreen(tx: tx)),
      );
    } on WalletException catch (e) {
      if (!context.mounted) return;
      await _showError(context, e.message);
    }
  }

  // ------------------------------------------------------------------
  static Future<bool?> _showConfirm(
    BuildContext context,
    TransactionType type,
    List<ConfirmRow> rows,
    double amount,
    double fee,
  ) {
    final total = type.isCredit ? amount : amount + fee;

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(type.icon, color: AppColors.primary, size: 30),
              ),
              const SizedBox(height: 12),
              Text(
                'Confirm ${type.label}',
                style:
                    const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    for (final r in rows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.label,
                                style: const TextStyle(
                                    color: AppColors.textMuted, fontSize: 13.5)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                r.value,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 18, color: AppColors.border),
                    Row(
                      children: [
                        const Text('Total',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15)),
                        const Spacer(),
                        Text(
                          Formatters.currency(total),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Cancel',
                      outlined: true,
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Confirm',
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  static Future<void> _showError(BuildContext context, String message) {
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.fromLTRB(24, 26, 24, 8),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.error_rounded,
                  size: 46, color: AppColors.error),
            ),
            const SizedBox(height: 16),
            const Text(
              'Transaction Failed',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 14, height: 1.5),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        actions: [
          PrimaryButton(label: 'OK', onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }
}