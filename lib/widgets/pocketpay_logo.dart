import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// The PocketPay mark: a wallet with a gold coin dropping into it.
/// Drawn in code (no image files), so it is sharp at every size.
class PocketPayMark extends CustomPainter {
  final Color body;
  final Color clasp;
  final Color dot;
  final Color sparkle;

  const PocketPayMark({
    required this.body,
    required this.clasp,
    required this.dot,
    required this.sparkle,
  });

  void _star(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100); // we draw on a 100 x 100 grid

    // Sparkles
    final sparklePaint = Paint()..color = sparkle;
    _star(canvas, const Offset(76, 22), 8, sparklePaint);
    _star(canvas, const Offset(25, 24), 4.5, sparklePaint);

    // Coin (drawn first so the wallet covers its lower half)
    const coinCenter = Offset(47, 32);
    canvas.drawCircle(coinCenter, 14, Paint()..color = const Color(0xFFFFC857));
    canvas.drawCircle(
      coinCenter,
      8.5,
      Paint()
        ..color = const Color(0xFFE0A526)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // Wallet body
    canvas.drawRRect(
      RRect.fromLTRBR(11, 38, 83, 82, const Radius.circular(12)),
      Paint()..color = body,
    );

    // Clasp tab
    canvas.drawRRect(
      RRect.fromLTRBR(56, 54, 89, 70, const Radius.circular(8)),
      Paint()..color = clasp,
    );
    canvas.drawCircle(const Offset(66, 62), 3.4, Paint()..color = dot);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PocketPayMark old) =>
      old.body != body ||
      old.clasp != clasp ||
      old.dot != dot ||
      old.sparkle != sparkle;
}

class PocketPayLogo extends StatelessWidget {
  final double size;

  /// true  = white tile with a purple wallet (use on purple backgrounds)
  /// false = purple tile with a white wallet (use on white backgrounds)
  final bool onDark;

  const PocketPayLogo({super.key, this.size = 90, this.onDark = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.15),
      decoration: BoxDecoration(
        color: onDark ? Colors.white : null,
        gradient: onDark ? null : AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: CustomPaint(
        painter: PocketPayMark(
          body: onDark ? AppColors.primary : Colors.white,
          clasp: AppColors.primaryDark,
          dot: Colors.white,
          sparkle: onDark ? AppColors.secondary : Colors.white,
        ),
      ),
    );
  }
}