import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'providers/download_provider.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF071429),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const El3AlmeyApp());
}

class El3AlmeyApp extends StatelessWidget {
  const El3AlmeyApp({
    super.key,
    this.enableLiveTicker = true,
    this.autoNavigateSplash = true,
  });

  final bool enableLiveTicker;
  final bool autoNavigateSplash;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          DownloadProvider(enableLiveTicker: enableLiveTicker)..initialize(),
      child: Consumer<DownloadProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'El3Almey Download Manager',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode:
                provider.settings.darkTheme ? ThemeMode.dark : ThemeMode.light,
            home: SplashScreen(autoNavigate: autoNavigateSplash),
          );
        },
      ),
    );
  }
}
