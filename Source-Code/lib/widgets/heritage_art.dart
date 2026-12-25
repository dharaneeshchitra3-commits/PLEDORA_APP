import 'dart:math';
import 'package:flutter/material.dart';
import '../core/app_config.dart';

/// Hand-drawn heritage ornamental motifs so the app looks premium without external assets.
class HeritagePatternPainter extends CustomPainter {
  final Color stroke;
  final double progress;

  const HeritagePatternPainter({required this.stroke, this.progress = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = min(size.width, size.height) * 0.42 * progress;

    canvas.drawCircle(Offset(cx, cy), r, paint);
    canvas.drawCircle(Offset(cx, cy), r * 0.82, paint);
    for (int i = 0; i < 12; i++) {
      final a = i * pi / 6;
      final p1 = Offset(cx + cos(a) * r * 0.82, cy + sin(a) * r * 0.82);
      final p2 = Offset(cx + cos(a) * r, cy + sin(a) * r);
      canvas.drawLine(p1, p2, paint);
      final petal = Path()
        ..moveTo(p1.dx, p1.dy)
        ..quadraticBezierTo(
          cx + cos(a + 0.18) * r * 0.62,
          cy + sin(a + 0.18) * r * 0.62,
          cx + cos(a + 0.52) * r * 0.82,
          cy + sin(a + 0.52) * r * 0.82,
        );
      canvas.drawPath(petal, paint);
    }
  }

  @override
  bool shouldRepaint(covariant HeritagePatternPainter old) => old.progress != progress || old.stroke != stroke;
}

class PledoraEmblem extends StatelessWidget {
  final double size;
  final Color background;
  final Color foreground;

  const PledoraEmblem({
    super.key,
    this.size = 120,
    this.background = AppColors.deepMaroon,
    this.foreground = AppColors.gold,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: background.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            painter: HeritagePatternPainter(stroke: foreground.withValues(alpha: 0.7)),
            size: Size(size, size),
          ),
          Icon(Icons.account_balance_rounded, size: size * 0.42, color: foreground),
        ],
      ),
    );
  }
}
