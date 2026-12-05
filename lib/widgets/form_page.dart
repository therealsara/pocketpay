import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class FormPage extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final GlobalKey<FormState>? formKey;
  final bool showBalance;

  const FormPage({
    super.key,
    required this.title,
    required this.children,
    this.formKey,
    this.showBalance = true,
  });

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
    if (formKey != null) content = Form(key: formKey, child: content);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title)),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          children: [
            if (showBalance) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded,
                        color: AppColors.primary, size: 22),
                    const SizedBox(width: 10),
                    const Text(
                      'Available balance',
                      style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                    ),
                    const Spacer(),
                    Text(
                      wallet.hideBalance
                          ? '৳ ••••••'
                          : Formatters.currency(wallet.balance),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(22),
                boxShadow: AppTheme.softShadow,
              ),
              child: content,
            ),
          ],
        ),
      ),
    );
  }
}

/// Row of tappable amount chips (৳500, ৳1000 ...) that fill an amount field.
class QuickAmounts extends StatelessWidget {
  final TextEditingController controller;
  final List<int> amounts;
  final VoidCallback? onChanged;

  const QuickAmounts({
    super.key,
    required this.controller,
    this.amounts = const [500, 1000, 2000, 5000],
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: amounts
          .map(
            (a) => ActionChip(
              label: Text('৳$a'),
              labelStyle: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              backgroundColor: AppColors.primary.withValues(alpha: 0.08),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              onPressed: () {
                controller.text = '$a';
                controller.selection = TextSelection.fromPosition(
                    TextPosition(offset: controller.text.length));
                onChanged?.call();
              },
            ),
          )
          .toList(),
    );
  }
}