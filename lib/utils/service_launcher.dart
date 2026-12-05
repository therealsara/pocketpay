import 'package:flutter/material.dart';
import '../screens/add_money_screen.dart';
import '../screens/bill_payment_screen.dart';
import '../screens/cash_out_screen.dart';
import '../screens/payment_screen.dart';
import '../screens/qr_payment_screen.dart';
import '../screens/recharge_screen.dart';
import '../screens/send_money_screen.dart';

enum ServiceId {
  sendMoney,
  addMoney,
  cashOut,
  recharge,
  payment,
  payBill,
  qrPayment,
}

class ServiceLauncher {
  static void open(BuildContext context, ServiceId id) {
    final Widget screen;

    switch (id) {
      case ServiceId.sendMoney:
        screen = const SendMoneyScreen();
        break;
      case ServiceId.addMoney:
        screen = const AddMoneyScreen();
        break;
      case ServiceId.cashOut:
        screen = const CashOutScreen();
        break;
      case ServiceId.recharge:
        screen = const RechargeScreen();
        break;
      case ServiceId.payment:
        screen = const PaymentScreen();
        break;
      case ServiceId.payBill:
        screen = const BillPaymentScreen();
        break;
      case ServiceId.qrPayment:
        screen = const QrPaymentScreen();
        break;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}