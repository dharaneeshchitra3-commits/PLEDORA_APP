import 'package:flutter/material.dart';
import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';

const String kAppName = AppConfig.appName;
const String kAppTagline = AppConfig.tagline;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PledoraApp());
}

class PledoraApp extends StatelessWidget {
  const PledoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '$kAppName - $kAppTagline',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: SplashScreen(
        onReady: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => WelcomeScreen(onContinue: () => Navigator.of(context).maybePop())),
        ),
      ),
    );
  }
}
