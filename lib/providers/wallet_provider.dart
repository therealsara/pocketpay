import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../services/wallet_service.dart';
import '../utils/formatters.dart';

class WalletProvider extends ChangeNotifier {
  final WalletService _service;
  WalletProvider(this._service);

  UserModel? _user;
  List<TransactionModel> _transactions = [];
  bool _hideBalance = false;
  String _lastPhone = '';

  // ---------- Getters ----------
  UserModel? get user => _user;
  bool get isLoggedIn => _user != null;
  double get balance => _user?.balance ?? 0;
  bool get hideBalance => _hideBalance;

  /// The number that last logged in or registered ('' on a fresh install).
  String get lastPhone => _lastPhone;

  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  List<TransactionModel> get recentTransactions =>
      _transactions.take(5).toList();

  // ---------- Startup ----------
  Future<void> init() async {
    await _service.seedDemoUser();
    _hideBalance = _service.hideBalance;
    _lastPhone = _service.lastPhone;
  }

  // ---------- Authentication ----------
  Future<bool> login(String phone, String pin) async {
    await Future.delayed(const Duration(milliseconds: 900)); // feels real
    final found = _service.login(phone, pin);
    if (found == null) return false;
    _user = found;
    _transactions = _service.loadTransactions(found.phone);
    _lastPhone = found.phone;
    await _service.setLastPhone(found.phone);
    notifyListeners();
    return true;
  }

  /// Throws [WalletException] if the number is already registered.
  Future<void> register(String name, String phone, String pin) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    await _service.register(name: name, phone: phone, pin: pin);
    _lastPhone = phone;
    await _service.setLastPhone(phone);
  }

  void logout() {
    _user = null;
    _transactions = [];
    notifyListeners();
  }

  // ---------- PIN ----------
  bool verifyPin(String pin) => _user?.pin == pin;

  Future<void> changePin(String oldPin, String newPin) async {
    final u = _user;
    if (u == null) throw WalletException('Please log in again');
    if (u.pin != oldPin) throw WalletException('Current PIN is incorrect');
    _user = u.copyWith(pin: newPin);
    await _service.saveUser(_user!);
    notifyListeners();
  }

  // ---------- Settings ----------
  Future<void> toggleHideBalance() async {
    _hideBalance = !_hideBalance;
    notifyListeners();
    await _service.setHideBalance(_hideBalance);
  }

  // ---------- THE CORE: every money operation uses this ----------
  /// Creates a transaction, updates the balance and saves everything.
  /// If the balance is too low, a FAILED record is saved and a
  /// [WalletException] is thrown so the screen can show the error.
  Future<TransactionModel> makeTransaction({
    required TransactionType type,
    required String title,
    required String counterparty,
    required double amount,
    double fee = 0,
    String? reference,
  }) async {
    final u = _user;
    if (u == null) throw WalletException('Please log in again');

    final totalDebit = amount + fee;

    // --- Not enough money ---
    if (!type.isCredit && totalDebit > u.balance) {
      final failed = TransactionModel(
        id: Formatters.generateTrxId(),
        type: type,
        title: title,
        counterparty: counterparty,
        amount: amount,
        fee: fee,
        status: TransactionStatus.failed,
        dateTime: DateTime.now(),
        reference: reference,
        balanceAfter: u.balance,
        failureReason: 'Insufficient balance',
      );
      _transactions.insert(0, failed);
      await _service.saveTransactions(u.phone, _transactions);
      notifyListeners();
      throw WalletException(
        'Insufficient balance. You need ${Formatters.currency(totalDebit)} '
        'but have ${Formatters.currency(u.balance)}.',
      );
    }

    // --- Success ---
    final newBalance = double.parse(
      (type.isCredit ? u.balance + amount : u.balance - totalDebit)
          .toStringAsFixed(2),
    );

    final tx = TransactionModel(
      id: Formatters.generateTrxId(),
      type: type,
      title: title,
      counterparty: counterparty,
      amount: amount,
      fee: fee,
      status: TransactionStatus.success,
      dateTime: DateTime.now(),
      reference: (reference == null || reference.trim().isEmpty)
          ? null
          : reference.trim(),
      balanceAfter: newBalance,
    );

    _user = u.copyWith(balance: newBalance);
    _transactions.insert(0, tx);

    await _service.saveUser(_user!);
    await _service.saveTransactions(u.phone, _transactions);
    notifyListeners();
    return tx;
  }
}