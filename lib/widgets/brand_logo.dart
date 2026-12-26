import 'package:material_ui/material_ui.dart';

/// Glossy 3D circular blue El3Almey download icon badge.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 120,
    this.showGlow = true,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.25, -0.35),
          radius: 0.95,
          colors: [
            Color(0xFF47BDFF),
            Color(0xFF1A84FF),
            Color(0xFF0A4FC2),
          ],
          stops: [0.0, 0.55, 1.0],
        ),
        border: Border.all(
          color: const Color(0xFF7DD4FF).withValues(alpha: 0.65),
          width: size * 0.032,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: const Color(0xFF1C8CFF).withValues(alpha: 0.55),
                  blurRadius: size * 0.35,
                  spreadRadius: size * 0.04,
                ),
                BoxShadow(
                  color: const Color(0xFF082D78).withValues(alpha: 0.8),
                  blurRadius: size * 0.2,
                  offset: Offset(0, size * 0.08),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Top glossy reflection arc
          Positioned(
            top: size * 0.06,
            child: Container(
              width: size * 0.66,
              height: size * 0.28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(size * 0.35),
                  bottom: Radius.circular(size * 0.18),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.38),
                    Colors.white.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
          ),
          // Download arrow + base bar
          CustomPaint(
            size: Size(size * 0.56, size * 0.56),
            painter: _DownloadGlyphPainter(),
          ),
        ],
      ),
    );
  }
}

class _DownloadGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shadowPaint = Paint()
      ..color = const Color(0xFF062C75).withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final arrowPath = Path()
      ..moveTo(w * 0.34, h * 0.08)
      ..lineTo(w * 0.66, h * 0.08)
      ..quadraticBezierTo(w * 0.70, h * 0.08, w * 0.70, h * 0.13)
      ..lineTo(w * 0.70, h * 0.42)
      ..lineTo(w * 0.85, h * 0.42)
      ..quadraticBezierTo(w * 0.91, h * 0.42, w * 0.87, h * 0.48)
      ..lineTo(w * 0.54, h * 0.78)
      ..quadraticBezierTo(w * 0.50, h * 0.82, w * 0.46, h * 0.78)
      ..lineTo(w * 0.13, h * 0.48)
      ..quadraticBezierTo(w * 0.09, h * 0.42, w * 0.15, h * 0.42)
      ..lineTo(w * 0.30, h * 0.42)
      ..lineTo(w * 0.30, h * 0.13)
      ..quadraticBezierTo(w * 0.30, h * 0.08, w * 0.34, h * 0.08)
      ..close();

    final barRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.83, w * 0.72, h * 0.13),
      Radius.circular(h * 0.065),
    );

    canvas.save();
    canvas.translate(0, h * 0.04);
    canvas.drawPath(arrowPath, shadowPaint);
    canvas.drawRRect(barRect, shadowPaint);
    canvas.restore();

    final whitePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white, Color(0xFFD9EEFF)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(arrowPath, whitePaint);
    canvas.drawRRect(barRect, whitePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
