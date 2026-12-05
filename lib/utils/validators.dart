class Validators {
  static const int pinLength = 5;

  /// Bangladeshi mobile number: starts with 01, 11 digits in total
  static final RegExp _bdPhone = RegExp(r'^01\d{9}$');

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 3) return 'Name is too short';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }
    if (!_bdPhone.hasMatch(value.trim())) {
      return 'Enter a valid 11-digit number starting with 01';
    }
    return null;
  }

  static String? pin(String? value) {
    if (value == null || value.isEmpty) return 'PIN is required';
    if (value.length != pinLength) return 'PIN must be $pinLength digits';
    if (!RegExp(r'^\d+$').hasMatch(value)) return 'PIN must be digits only';
    return null;
  }

  static String? confirmPin(String? value, String original) {
    final basic = pin(value);
    if (basic != null) return basic;
    if (value != original) return 'PINs do not match';
    return null;
  }

  /// Amount validator. Balance check is done later in the wallet logic.
  static String? amount(String? value, {double min = 10, double max = 50000}) {
    if (value == null || value.trim().isEmpty) return 'Amount is required';
    final n = double.tryParse(value.trim());
    if (n == null) return 'Enter a valid amount';
    if (n <= 0) return 'Amount must be greater than zero';
    if (n < min) return 'Minimum amount is ৳${min.toStringAsFixed(0)}';
    if (n > max) return 'Maximum amount is ৳${max.toStringAsFixed(0)}';
    return null;
  }
}