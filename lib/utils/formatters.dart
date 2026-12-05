import 'dart:math';
import 'package:intl/intl.dart';

class Formatters {
  /// 25000 -> ৳25,000.00  (Bangladeshi/lakh style grouping: ৳1,25,000.00)
  static String currency(double amount) {
    final f = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '৳',
      decimalDigits: 2,
    );
    return f.format(amount);
  }

  /// 25000 -> ৳25,000  (no decimals, for big display of whole amounts)
  static String currencyShort(double amount) {
    final f = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '৳',
      decimalDigits: amount == amount.roundToDouble() ? 0 : 2,
    );
    return f.format(amount);
  }

  /// 04 Dec 2026, 10:30 AM
  static String dateTime(DateTime d) =>
      DateFormat('dd MMM yyyy, hh:mm a').format(d);

  /// 04 Dec 2026
  static String date(DateTime d) => DateFormat('dd MMM yyyy').format(d);

  /// 10:30 AM
  static String time(DateTime d) => DateFormat('hh:mm a').format(d);

  /// 01712345678 -> 017XX-XXX678
  static String maskPhone(String phone) {
    if (phone.length != 11) return phone;
    return '${phone.substring(0, 3)}XX-XXX${phone.substring(8)}';
  }

  /// Random transaction ID like PP8K3M2QXA
  static String generateTrxId() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random();
    final code =
        List.generate(8, (_) => chars[rnd.nextInt(chars.length)]).join();
    return 'PP$code';
  }
}