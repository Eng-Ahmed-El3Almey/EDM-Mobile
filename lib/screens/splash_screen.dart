import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../widgets/brand_logo.dart';
import '../widgets/wave_background.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.autoNavigate = true});

  final bool autoNavigate;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    if (widget.autoNavigate) {
      _navTimer = Timer(const Duration(milliseconds: 2200), _goHome);
    }
  }

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const MainShell(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _goHome,
        child: WaveBackground(
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                const BrandLogo(size: 138),
                const SizedBox(height: 28),
                const Text(
                  'El3Almey',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Download Manager',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Download Faster.\nEnjoy More.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 16.5,
                    height: 1.45,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const Spacer(flex: 3),
                AnimatedBuilder(
                  animation: _spinController,
                  builder: (_, _) => Transform.rotate(
                    angle: _spinController.value * 2 * math.pi,
                    child: CustomPaint(
                      size: const Size(48, 48),
                      painter: _GradientArcSpinnerPainter(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Initializing ...',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientArcSpinnerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(3, 3, size.width - 6, size.height - 6);
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5;
    canvas.drawOval(rect, bgPaint);

    final sweepPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0x0033A1FF),
          Color(0xFF33A1FF),
          Color(0xFFD6EEFF),
        ],
        stops: [0.0, 0.72, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 1.55, false, sweepPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
