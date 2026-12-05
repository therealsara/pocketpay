import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/transaction_flow.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/form_page.dart';
import '../widgets/primary_button.dart';

class QrMerchant {
  final String name;
  final String code;
  const QrMerchant(this.name, this.code);
}

const _qrMerchants = [
  QrMerchant('Agora Superstore', 'MQR-100234'),
  QrMerchant('Metro Cafe', 'MQR-100871'),
  QrMerchant('City Pharmacy', 'MQR-101456'),
  QrMerchant('Fresh Bakery', 'MQR-102093'),
  QrMerchant('Book Corner', 'MQR-102788'),
];

// ======================================================================
//  Scanner screen
// ======================================================================
class QrPaymentScreen extends StatefulWidget {
  const QrPaymentScreen({super.key});

  @override
  State<QrPaymentScreen> createState() => _QrPaymentScreenState();
}

class _QrPaymentScreenState extends State<QrPaymentScreen>
    with SingleTickerProviderStateMixin {
  static const double _frame = 250;

  late final AnimationController _anim;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _scan(QrMerchant merchant) async {
    if (_scanning) return;
    setState(() => _scanning = true);
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => QrAmountScreen(merchant: merchant)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14101C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('QR Payment'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text(
              _scanning ? 'QR code detected...' : 'Align the merchant QR code inside the frame',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: _frame,
              height: _frame,
              child: Stack(
                children: [
                  // Fake QR pattern in the background
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Opacity(
                        opacity: _scanning ? 0.9 : 0.18,
                        child: const CustomPaint(painter: _FakeQrPainter()),
                      ),
                    ),
                  ),
                  // Scan line
                  AnimatedBuilder(
                    animation: _anim,
                    builder: (_, _) => Positioned(
                      top: 10 + _anim.value * (_frame - 24),
                      left: 14,
                      right: 14,
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.secondary.withValues(alpha: 0.8),
                              blurRadius: 14,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Corner brackets
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CornerPainter(
                        _scanning ? AppColors.success : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            if (_scanning)
              const SizedBox(
                height: 54,
                child: Center(
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.6, color: Colors.white),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: PrimaryButton(
                  label: 'Simulate Scan',
                  icon: Icons.qr_code_scanner_rounded,
                  onPressed: () => _scan(
                    _qrMerchants[Random().nextInt(_qrMerchants.length)],
                  ),
                ),
              ),
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Or pick a merchant to scan',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _qrMerchants
                        .map((m) => ActionChip(
                              avatar: const Icon(Icons.qr_code_2_rounded,
                                  size: 18, color: AppColors.primary),
                              label: Text(m.name),
                              labelStyle: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5),
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.08),
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              onPressed: _scanning ? null : () => _scan(m),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Camera scanning is simulated for this academic demo.',
                    style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================================
//  Amount screen (after scan)
// ======================================================================
class QrAmountScreen extends StatefulWidget {
  final QrMerchant merchant;
  const QrAmountScreen({super.key, required this.merchant});

  @override
  State<QrAmountScreen> createState() => _QrAmountScreenState();
}

class _QrAmountScreenState extends State<QrAmountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _refCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final m = widget.merchant;
    final amount = double.parse(_amountCtrl.text.trim());
    final ref = _refCtrl.text.trim();

    TransactionFlow.run(
      context,
      type: TransactionType.qrPayment,
      title: 'QR Payment to ${m.name}',
      counterparty: m.name,
      amount: amount,
      reference: ref.isEmpty ? m.code : ref,
      rows: [
        ConfirmRow('Merchant', m.name),
        ConfirmRow('QR Code', m.code),
        ConfirmRow('Amount', Formatters.currency(amount)),
        const ConfirmRow('Fee', '৳0.00 (Free)'),
        if (ref.isNotEmpty) ConfirmRow('Reference', ref),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.merchant;

    return FormPage(
      title: 'QR Payment',
      formKey: _formKey,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.storefront_rounded,
                    color: AppColors.success),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.name,
                        style: const TextStyle(
                            fontSize: 15.5, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(m.code,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                  ],
                ),
              ),
              const Icon(Icons.verified_rounded, color: AppColors.success),
            ],
          ),
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: 'Amount',
          hint: 'Enter amount',
          controller: _amountCtrl,
          keyboardType: TextInputType.number,
          prefixText: '৳ ',
          maxLength: 6,
          autofocus: true,
          textInputAction: TextInputAction.next,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) => Validators.amount(v, min: 10, max: 25000),
        ),
        const SizedBox(height: 6),
        QuickAmounts(
          controller: _amountCtrl,
          amounts: const [100, 250, 500, 1000],
        ),
        const SizedBox(height: 14),
        CustomTextField(
          label: 'Reference (optional)',
          hint: 'e.g. Table 4',
          controller: _refCtrl,
          prefixIcon: Icons.edit_note_rounded,
          maxLength: 30,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Continue', onPressed: _continue),
      ],
    );
  }
}

// ======================================================================
//  Painters
// ======================================================================
class _CornerPainter extends CustomPainter {
  final Color color;
  const _CornerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    const len = 36.0;
    final w = size.width;
    final h = size.height;

    canvas.drawPath(
        Path()
          ..moveTo(0, len)
          ..lineTo(0, 0)
          ..lineTo(len, 0),
        p);
    canvas.drawPath(
        Path()
          ..moveTo(w - len, 0)
          ..lineTo(w, 0)
          ..lineTo(w, len),
        p);
    canvas.drawPath(
        Path()
          ..moveTo(0, h - len)
          ..lineTo(0, h)
          ..lineTo(len, h),
        p);
    canvas.drawPath(
        Path()
          ..moveTo(w - len, h)
          ..lineTo(w, h)
          ..lineTo(w, h - len),
        p);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter old) => old.color != color;
}

/// Draws a decorative QR-like grid (purely visual).
class _FakeQrPainter extends CustomPainter {
  const _FakeQrPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const n = 21;
    final cell = size.width / n;
    final paint = Paint()..color = Colors.white;
    final rnd = Random(7);

    bool inFinder(int r, int c) =>
        (r < 7 && c < 7) || (r < 7 && c >= n - 7) || (r >= n - 7 && c < 7);

    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        if (inFinder(r, c)) continue;
        if (rnd.nextBool()) {
          canvas.drawRect(
              Rect.fromLTWH(c * cell, r * cell, cell - 1, cell - 1), paint);
        }
      }
    }

    void finder(int r0, int c0) {
      final x = c0 * cell;
      final y = r0 * cell;
      canvas.drawRect(Rect.fromLTWH(x, y, cell * 7, cell * 7), paint);
      canvas.drawRect(
          Rect.fromLTWH(x + cell, y + cell, cell * 5, cell * 5),
          Paint()..color = const Color(0xFF14101C));
      canvas.drawRect(
          Rect.fromLTWH(x + cell * 2, y + cell * 2, cell * 3, cell * 3), paint);
    }

    finder(0, 0);
    finder(0, n - 7);
    finder(n - 7, 0);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}