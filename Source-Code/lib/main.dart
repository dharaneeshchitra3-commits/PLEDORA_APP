import 'package:flutter/material.dart';
import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'data/app_store.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/app_shell.dart';
import 'screens/dashboard_screen.dart';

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
      home: const PledoraEntry(),
      routes: {'/pledge-taker': (_) => const _ComingSoon(title: 'Take a Pledge')},
    );
  }
}

class PledoraEntry extends StatefulWidget {
  const PledoraEntry({super.key});

  @override
  State<PledoraEntry> createState() => _PledoraEntryState();
}

class _PledoraEntryState extends State<PledoraEntry> {
  final AppStore store = AppStore();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    store.load().then((_) {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return SplashScreen(onReady: () => setState(() => _ready = true));
    }
    return _GuestGate(store: store);
  }
}

class _GuestGate extends StatelessWidget {
  final AppStore store;

  const _GuestGate({required this.store});

  @override
  Widget build(BuildContext context) {
    return WelcomeScreen(
      onContinue: () {
        final tab = ValueNotifier<int>(0);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => AppShell(
              store: store,
              tabNotifier: tab,
              pages: [
                DashboardScreen(store: store, onNavigate: (i) => tab.value = i),
                const _ComingSoon(title: 'Pledges'),
                const _ComingSoon(title: 'Challenges'),
                const _ComingSoon(title: 'Resources'),
                const _ComingSoon(title: 'Profile'),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ComingSoon extends StatelessWidget {
  final String title;

  const _ComingSoon({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('$title — coming in next milestone'));
  }
}
