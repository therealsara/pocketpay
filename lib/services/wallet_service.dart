import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../utils/formatters.dart';
import 'storage_service.dart';

/// A friendly error that screens can show directly to the user.
class WalletException implements Exception {
  final String message;
  WalletException(this.message);

  @override
  String toString() => message;
}

class WalletService {
  final StorageService storage;
  WalletService(this.storage);

  static const String demoPhone = '01234567890';
  static const String demoPin = '12345';
  static const double demoBalance = 25000;
  static const double welcomeBonus = 10;

  /// Cash Out fee: 1.85% (similar to real mobile wallets).
  static double cashOutFee(double amount) =>
      double.parse((amount * 0.0185).toStringAsFixed(2));

  // ---------- Demo data ----------
  Future<void> seedDemoUser() async {
    final users = storage.loadUsers();
    if (users.any((u) => u.phone == demoPhone)) return;

    users.add(UserModel(
      name: 'Rahim Ahmed',
      phone: demoPhone,
      pin: demoPin,
      balance: demoBalance,
      createdAt: DateTime.now(),
    ));
    await storage.saveUsers(users);

    final now = DateTime.now();
    final samples = <TransactionModel>[
      TransactionModel(
        id: 'PPDEMO0005',
        type: TransactionType.recharge,
        title: 'Recharge Grameenphone (Prepaid)',
        counterparty: '01819876543',
        amount: 100,
        status: TransactionStatus.success,
        dateTime: now.subtract(const Duration(hours: 2)),
        balanceAfter: 25000,
      ),
      TransactionModel(
        id: 'PPDEMO0004',
        type: TransactionType.payment,
        title: 'Payment to Agora Superstore',
        counterparty: 'Agora Superstore',
        amount: 850,
        status: TransactionStatus.success,
        dateTime: now.subtract(const Duration(days: 1, hours: 3)),
        reference: 'Groceries',
        balanceAfter: 25100,
      ),
      TransactionModel(
        id: 'PPDEMO0003',
        type: TransactionType.sendMoney,
        title: 'Send Money to 01911223344',
        counterparty: '01911223344',
        amount: 1500,
        status: TransactionStatus.success,
        dateTime: now.subtract(const Duration(days: 2, hours: 5)),
        reference: 'Lunch share',
        balanceAfter: 25950,
      ),
      TransactionModel(
        id: 'PPDEMO0002',
        type: TransactionType.cashOut,
        title: 'Cash Out from Agent',
        counterparty: '01555667788',
        amount: 2000,
        fee: 37,
        status: TransactionStatus.success,
        dateTime: now.subtract(const Duration(days: 3, hours: 1)),
        balanceAfter: 27450,
      ),
      TransactionModel(
        id: 'PPDEMO0001',
        type: TransactionType.addMoney,
        title: 'Add Money from City Bank',
        counterparty: 'City Bank',
        amount: 10000,
        status: TransactionStatus.success,
        dateTime: now.subtract(const Duration(days: 5)),
        balanceAfter: 29487,
      ),
    ];
    await storage.saveTransactions(demoPhone, samples);
  }

  // ---------- Authentication ----------
  UserModel? login(String phone, String pin) {
    for (final u in storage.loadUsers()) {
      if (u.phone == phone && u.pin == pin) return u;
    }
    return null;
  }

  Future<UserModel> register({
    required String name,
    required String phone,
    required String pin,
  }) async {
    final users = storage.loadUsers();
    if (users.any((u) => u.phone == phone)) {
      throw WalletException('This mobile number is already registered');
    }

    final user = UserModel(
      name: name.trim(),
      phone: phone,
      pin: pin,
      balance: welcomeBonus,
      createdAt: DateTime.now(),
    );
    users.add(user);
    await storage.saveUsers(users);

    final bonus = TransactionModel(
      id: Formatters.generateTrxId(),
      type: TransactionType.addMoney,
      title: 'Welcome Bonus',
      counterparty: 'PocketPay',
      amount: welcomeBonus,
      status: TransactionStatus.success,
      dateTime: DateTime.now(),
      balanceAfter: welcomeBonus,
    );
    await storage.saveTransactions(phone, [bonus]);
    return user;
  }

  Future<void> saveUser(UserModel updated) async {
    final users = storage.loadUsers();
    final i = users.indexWhere((u) => u.phone == updated.phone);
    if (i == -1) return;
    users[i] = updated;
    await storage.saveUsers(users);
  }

  // ---------- Transactions ----------
  List<TransactionModel> loadTransactions(String phone) {
    final list = storage.loadTransactions(phone);
    list.sort((a, b) => b.dateTime.compareTo(a.dateTime)); // newest first
    return list;
  }

  Future<void> saveTransactions(String phone, List<TransactionModel> txs) =>
      storage.saveTransactions(phone, txs);

  // ---------- Settings ----------
  bool get hideBalance => storage.loadHideBalance();
  Future<void> setHideBalance(bool v) => storage.saveHideBalance(v);
    String get lastPhone => storage.loadLastPhone();
  Future<void> setLastPhone(String phone) => storage.saveLastPhone(phone);
}