import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';

/// The only class that talks to SharedPreferences (phone storage).
class StorageService {
  static const String _usersKey = 'pp_users';
  static const String _hideBalanceKey = 'pp_hide_balance';
  static const String _lastPhoneKey = 'pp_last_phone';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ---------- Users ----------
  List<UserModel> loadUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveUsers(List<UserModel> users) async {
    final raw = jsonEncode(users.map((u) => u.toJson()).toList());
    await _prefs.setString(_usersKey, raw);
  }

  // ---------- Transactions (one list per user) ----------
  String _txKey(String phone) => 'pp_tx_$phone';

  List<TransactionModel> loadTransactions(String phone) {
    final raw = _prefs.getString(_txKey(phone));
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTransactions(
      String phone, List<TransactionModel> txs) async {
    final raw = jsonEncode(txs.map((t) => t.toJson()).toList());
    await _prefs.setString(_txKey(phone), raw);
  }

  // ---------- Settings ----------
  bool loadHideBalance() => _prefs.getBool(_hideBalanceKey) ?? false;

  Future<void> saveHideBalance(bool value) async {
    await _prefs.setBool(_hideBalanceKey, value);
  }

  // ---------- Last logged-in number ----------
  String loadLastPhone() => _prefs.getString(_lastPhoneKey) ?? '';

  Future<void> saveLastPhone(String phone) async {
    await _prefs.setString(_lastPhoneKey, phone);
  }
}