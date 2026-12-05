import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

/// Bottom sheet with a PIN keypad. Returns true if the PIN was correct.
class PinSheet extends StatefulWidget {
  const PinSheet({super.key});

  static Future<bool> show(BuildContext context) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const PinSheet(),
    );
    return result ?? false;
  }

  @override
  State<PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends State<PinSheet> {
  static const int _maxAttempts = 3;

  String _pin = '';
  String? _error;
  int _attempts = 0;
  bool _locked = false;

  void _digit(String d) {
    if (_locked || _pin.length >= Validators.pinLength) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pin += d;
      _error = null;
    });
    if (_pin.length == Validators.pinLength) _verify();
  }

  void _back() {
    if (_locked || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _error = null;
    });
  }

  Future<void> _verify() async {
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;

    if (context.read<WalletProvider>().verifyPin(_pin)) {
      Navigator.pop(context, true);
      return;
    }

    _attempts++;
    if (_attempts >= _maxAttempts) {
      setState(() {
        _locked = true;
        _pin = '';
        _error = 'Too many wrong attempts. Transaction cancelled.';
      });
      await Future.delayed(const Duration(milliseconds: 1300));
      if (mounted) Navigator.pop(context, false);
      return;
    }

    HapticFeedback.heavyImpact();
    setState(() {
      _pin = '';
      _error = 'Incorrect PIN. ${_maxAttempts - _attempts} attempt(s) left.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasError = _error != null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Enter your PIN',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Enter your 5-digit PocketPay PIN to confirm',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(Validators.pinLength, (i) {
                final filled = i < _pin.length;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? (hasError ? AppColors.error : AppColors.primary)
                        : Colors.transparent,
                    border: Border.all(
                      color: hasError ? AppColors.error : AppColors.primary,
                      width: 2,
                    ),
                  ),
                );
              }),
            ),
            SizedBox(
              height: 36,
              child: Center(
                child: Text(
                  _error ?? '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.error,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['', '0', 'back'],
            ])
              Row(
                children: row.map((k) {
                  if (k.isEmpty) return const Expanded(child: SizedBox());
                  return Expanded(
                    child: _Key(
                      label: k,
                      onTap: k == 'back' ? _back : () => _digit(k),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _Key({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Center(
          child: label == 'back'
              ? const Icon(Icons.backspace_outlined,
                  color: AppColors.textMuted, size: 24)
              : Text(
                  label,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMain,
                  ),
                ),
        ),
      ),
    );
  }
}