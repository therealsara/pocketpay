import 'package:flutter/material.dart';

enum TransactionType {
  sendMoney,
  addMoney,
  cashOut,
  recharge,
  payment,
  billPayment,
  qrPayment,
}

enum TransactionStatus { success, failed }

extension TransactionTypeX on TransactionType {
  String get label {
    switch (this) {
      case TransactionType.sendMoney:
        return 'Send Money';
      case TransactionType.addMoney:
        return 'Add Money';
      case TransactionType.cashOut:
        return 'Cash Out';
      case TransactionType.recharge:
        return 'Mobile Recharge';
      case TransactionType.payment:
        return 'Payment';
      case TransactionType.billPayment:
        return 'Pay Bill';
      case TransactionType.qrPayment:
        return 'QR Payment';
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionType.sendMoney:
        return Icons.send_rounded;
      case TransactionType.addMoney:
        return Icons.add_card_rounded;
      case TransactionType.cashOut:
        return Icons.payments_rounded;
      case TransactionType.recharge:
        return Icons.phone_android_rounded;
      case TransactionType.payment:
        return Icons.storefront_rounded;
      case TransactionType.billPayment:
        return Icons.receipt_long_rounded;
      case TransactionType.qrPayment:
        return Icons.qr_code_2_rounded;
    }
  }

  /// Only Add Money brings money IN. Everything else takes money OUT.
  bool get isCredit => this == TransactionType.addMoney;
}

class TransactionModel {
  final String id;
  final TransactionType type;
  final String title;
  final String counterparty;
  final double amount;
  final double fee;
  final TransactionStatus status;
  final DateTime dateTime;
  final String? reference;
  final double balanceAfter;
  final String? failureReason;

  const TransactionModel({
    required this.id,
    required this.type,
    required this.title,
    required this.counterparty,
    required this.amount,
    this.fee = 0,
    required this.status,
    required this.dateTime,
    this.reference,
    required this.balanceAfter,
    this.failureReason,
  });

  bool get isCredit => type.isCredit;
  bool get isSuccess => status == TransactionStatus.success;

  /// Total effect on wallet (amount + fee for debits).
  double get totalAmount => isCredit ? amount : amount + fee;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'counterparty': counterparty,
        'amount': amount,
        'fee': fee,
        'status': status.name,
        'dateTime': dateTime.toIso8601String(),
        'reference': reference,
        'balanceAfter': balanceAfter,
        'failureReason': failureReason,
      };

  factory TransactionModel.fromJson(Map<String, dynamic> j) =>
      TransactionModel(
        id: j['id'] as String,
        type: TransactionType.values.byName(j['type'] as String),
        title: j['title'] as String,
        counterparty: j['counterparty'] as String,
        amount: (j['amount'] as num).toDouble(),
        fee: (j['fee'] as num).toDouble(),
        status: TransactionStatus.values.byName(j['status'] as String),
        dateTime: DateTime.parse(j['dateTime'] as String),
        reference: j['reference'] as String?,
        balanceAfter: (j['balanceAfter'] as num).toDouble(),
        failureReason: j['failureReason'] as String?,
      );
}