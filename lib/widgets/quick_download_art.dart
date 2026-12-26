import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Clapperboard + play button + cloud download vector illustration
/// displayed at the bottom of the Quick Download screen.
class QuickDownloadArt extends StatelessWidget {
  const QuickDownloadArt({super.key, this.size = 148});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.15,
      height: size * 0.88,
      child: CustomPaint(painter: _ClapperCloudPainter()),
    );
  }
}

class _ClapperCloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft ambient radial glow behind artwork
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.58),
        width: w * 0.9,
        height: h * 0.6,
      ),
      Paint()
        ..color = const Color(0xFF1F82FF).withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    // Tilted clapperboard body
    canvas.save();
    canvas.translate(w * 0.44, h * 0.50);
    canvas.rotate(-0.14);

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: const Offset(0, 6),
        width: w * 0.56,
        height: h * 0.48,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF28559F), Color(0xFF132D61)],
        ).createShader(bodyRect.outerRect),
    );

    // Clapper stripes top bar
    canvas.save();
    canvas.translate(-w * 0.28, -h * 0.22);
    canvas.rotate(-0.10);
    final topBar = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, -14, w * 0.56, 18),
      const Radius.circular(5),
    );
    canvas.clipRRect(topBar);
    canvas.drawRect(
      Rect.fromLTWH(0, -14, w * 0.56, 18),
      Paint()..color = const Color(0xFF3A75CF),
    );
    final stripePaint = Paint()..color = const Color(0xFF8CC5FF);
    for (var i = 0; i < 4; i++) {
      final sx = i * (w * 0.14) + 6;
      final path = Path()
        ..moveTo(sx, -16)
        ..lineTo(sx + 10, -16)
        ..lineTo(sx + 2, 6)
        ..lineTo(sx - 8, 6)
        ..close();
      canvas.drawPath(path, stripePaint);
    }
    canvas.restore();

    // Play triangle inside clapperboard
    final playPath = Path()
      ..moveTo(-10, -8)
      ..lineTo(18, 6)
      ..lineTo(-10, 20)
      ..close();
    canvas.drawPath(
      playPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF9CD4FF), Colors.white],
        ).createShader(const Rect.fromLTWH(-10, -8, 28, 28)),
    );
    canvas.restore();

    // Cloud download badge floating on bottom-right
    final cloudCenter = Offset(w * 0.69, h * 0.68);
    final cloudPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFB5E2FF), Color(0xFF47A6FF)],
      ).createShader(
        Rect.fromCenter(center: cloudCenter, width: w * 0.36, height: h * 0.3),
      );

    final cloudPath = Path();
    cloudPath.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cloudCenter.dx, cloudCenter.dy + 8),
          width: w * 0.35,
          height: h * 0.21,
        ),
        const Radius.circular(18),
      ),
    );
    cloudPath.addOval(
      Rect.fromCircle(
        center: Offset(cloudCenter.dx - w * 0.05, cloudCenter.dy - 2),
        radius: h * 0.13,
      ),
    );
    cloudPath.addOval(
      Rect.fromCircle(
        center: Offset(cloudCenter.dx + w * 0.06, cloudCenter.dy + 1),
        radius: h * 0.10,
      ),
    );
    canvas.drawPath(cloudPath, cloudPaint);

    // Down arrow inside cloud
    final ax = cloudCenter.dx;
    final ay = cloudCenter.dy + 6;
    final arrowPaint = Paint()..color = const Color(0xFF0A43A6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(ax, ay - 6), width: 7, height: 14),
        const Radius.circular(3),
      ),
      arrowPaint,
    );
    final tip = Path()
      ..moveTo(ax - 9, ay - 2)
      ..lineTo(ax + 9, ay - 2)
      ..lineTo(ax, ay + 10)
      ..close();
    canvas.drawPath(tip, arrowPaint);

    // Tiny decorative sparkle dots
    final dotPaint = Paint()..color = const Color(0xFF5FB8FF).withValues(alpha: 0.7);
    canvas.drawCircle(Offset(w * 0.16, h * 0.26), math.min(w, h) * 0.018, dotPaint);
    canvas.drawCircle(Offset(w * 0.85, h * 0.28), math.min(w, h) * 0.022, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
