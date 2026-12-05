import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/wallet_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/transaction_tile.dart';

class _Filter {
  final String label;
  final bool Function(TransactionModel) test;
  const _Filter(this.label, this.test);
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static final _filters = <_Filter>[
    _Filter('All', (t) => true),
    _Filter('Send Money', (t) => t.type == TransactionType.sendMoney),
    _Filter('Add Money', (t) => t.type == TransactionType.addMoney),
    _Filter('Cash Out', (t) => t.type == TransactionType.cashOut),
    _Filter('Recharge', (t) => t.type == TransactionType.recharge),
    _Filter(
        'Payments',
        (t) =>
            t.type == TransactionType.payment ||
            t.type == TransactionType.qrPayment),
    _Filter('Bills', (t) => t.type == TransactionType.billPayment),
    _Filter('Failed', (t) => !t.isSuccess),
  ];

  final _searchCtrl = TextEditingController();
  int _filterIndex = 0;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<WalletProvider>().transactions;
    final q = _query.trim().toLowerCase();

    final list = all.where((t) {
      if (!_filters[_filterIndex].test(t)) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.counterparty.toLowerCase().contains(q) ||
          t.id.toLowerCase().contains(q) ||
          t.type.label.toLowerCase().contains(q);
    }).toList();

    // Build a flat list of: String (date header) or TransactionModel
    final items = <Object>[];
    String? lastLabel;
    for (final t in list) {
      final label = _dayLabel(t.dateTime);
      if (label != lastLabel) {
        items.add(label);
        lastLabel = label;
      }
      items.add(t);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Transaction History'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // ---------- Search ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search name, number or ID',
                prefixIcon:
                    const Icon(Icons.search_rounded, color: AppColors.secondary),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded,
                            color: AppColors.textMuted),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),

          // ---------- Filter chips ----------
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final sel = i == _filterIndex;
                return ChoiceChip(
                  label: Text(_filters[i].label),
                  selected: sel,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                      color: sel ? AppColors.primary : AppColors.border),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: sel ? Colors.white : AppColors.textMain,
                  ),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  onSelected: (_) => setState(() => _filterIndex = i),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${list.length} transaction${list.length == 1 ? '' : 's'}',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textMuted),
              ),
            ),
          ),

          // ---------- List ----------
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.receipt_long_outlined,
                            size: 64, color: AppColors.secondary),
                        SizedBox(height: 12),
                        Text('No transactions found',
                            style: TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  )
                : ListView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final item = items[i];
                      if (item is String) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(4, 12, 0, 8),
                          child: Text(
                            item,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondary,
                            ),
                          ),
                        );
                      }
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppTheme.softShadow,
                        ),
                        child: TransactionTile(tx: item as TransactionModel),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}