import 'package:material_ui/material_ui.dart';

/// Color tokens extracted directly from the El3Almey Download Manager UI showcase.
class AppColors {
  AppColors._();

  // Dark Navy Core Palette
  static const Color bgDarkTop = Color(0xFF0A1D3D);
  static const Color bgDarkMid = Color(0xFF07152D);
  static const Color bgDarkBottom = Color(0xFF040D1E);

  static const Color surfaceDark = Color(0xFF0E203E);
  static const Color surfaceDarkElevated = Color(0xFF13294E);
  static const Color surfaceDarkInput = Color(0xFF102444);
  static const Color borderDark = Color(0xFF1E3A66);
  static const Color navBarDark = Color(0xFF071429);

  // Light Mode Complementary Palette
  static const Color bgLight = Color(0xFFF3F6FC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceLightInput = Color(0xFFEBF1FA);
  static const Color borderLight = Color(0xFFD2DEEF);
  static const Color navBarLight = Color(0xFFFFFFFF);

  // Brand Electric Blue Accents
  static const Color primary = Color(0xFF1E82F7);
  static const Color primaryBright = Color(0xFF33A1FF);
  static const Color primaryDeep = Color(0xFF0D59C7);
  static const Color accentCyan = Color(0xFF2CCBFF);
  static const Color accentGold = Color(0xFFF5B727);
  static const Color success = Color(0xFF19B36B);
  static const Color danger = Color(0xFFE24A56);
  static const Color youtubeRed = Color(0xFFFF2424);

  // Dashboard Status Card Gradients
  static const LinearGradient totalCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B58BF), Color(0xFF187CF2)],
  );

  static const LinearGradient activeCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A6943), Color(0xFF119863)],
  );

  static const LinearGradient completedCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3C3399), Color(0xFF634ED1)],
  );

  static const LinearGradient failedCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6E1C2D), Color(0xFFA62C42)],
  );

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF1672E8), Color(0xFF2A9BFF)],
  );

  static const LinearGradient audioThumbGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1669E8), Color(0xFF3BA8FF)],
  );

  // Text Colors
  static const Color textDarkPrimary = Color(0xFFFFFFFF);
  static const Color textDarkSecondary = Color(0xFF9AB0CE);
  static const Color textDarkMuted = Color(0xFF6F87A8);

  static const Color textLightPrimary = Color(0xFF0B1C36);
  static const Color textLightSecondary = Color(0xFF526685);
  static const Color textLightMuted = Color(0xFF7B8FA9);
}
