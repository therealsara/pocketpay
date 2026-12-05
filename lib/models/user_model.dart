class UserModel {
  final String name;
  final String phone;
  final String pin;
  final double balance;
  final DateTime createdAt;

  const UserModel({
    required this.name,
    required this.phone,
    required this.pin,
    required this.balance,
    required this.createdAt,
  });

  String get initial => name.trim().isEmpty ? 'U' : name.trim()[0].toUpperCase();

  String get firstName => name.trim().split(' ').first;

  UserModel copyWith({String? name, String? pin, double? balance}) {
    return UserModel(
      name: name ?? this.name,
      phone: phone,
      pin: pin ?? this.pin,
      balance: balance ?? this.balance,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'pin': pin,
        'balance': balance,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        name: j['name'] as String,
        phone: j['phone'] as String,
        pin: j['pin'] as String,
        balance: (j['balance'] as num).toDouble(),
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}