import 'package:material_ui/material_ui.dart';

/// Sweeping deep-blue layered wave background used on the Splash screen.
class WaveBackground extends StatelessWidget {
  const WaveBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _SplashWavePainter()),
        child,
      ],
    );
  }
}

class _SplashWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0A2E72),
          Color(0xFF051842),
          Color(0xFF030B1D),
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), basePaint);

    // Top diagonal sweeping highlight
    final topWave = Path()
      ..moveTo(0, h * 0.12)
      ..cubicTo(w * 0.35, h * 0.02, w * 0.65, h * 0.25, w, h * 0.18)
      ..lineTo(w, h * 0.42)
      ..cubicTo(w * 0.68, h * 0.48, w * 0.30, h * 0.22, 0, h * 0.36)
      ..close();
    canvas.drawPath(
      topWave,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A6BFF).withValues(alpha: 0.34),
            const Color(0xFF0A3991).withValues(alpha: 0.08),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.5)),
    );

    // Bottom sweeping electric blue ribbon
    final midWave = Path()
      ..moveTo(0, h * 0.72)
      ..cubicTo(w * 0.28, h * 0.64, w * 0.62, h * 0.80, w, h * 0.68)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      midWave,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF135BD6),
            Color(0xFF082E7A),
            Color(0xFF041330),
          ],
          stops: [0.0, 0.35, 1.0],
        ).createShader(Rect.fromLTWH(0, h * 0.62, w, h * 0.38)),
    );

    // Foreground dark wave crest
    final bottomWave = Path()
      ..moveTo(0, h * 0.79)
      ..cubicTo(w * 0.35, h * 0.73, w * 0.68, h * 0.85, w, h * 0.77)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      bottomWave,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF08235C),
            Color(0xFF030B1D),
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.73, w, h * 0.27)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
