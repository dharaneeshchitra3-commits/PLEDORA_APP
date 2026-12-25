import 'package:flutter/material.dart';
import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'core/responsive.dart';
import 'data/app_store.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/app_shell.dart';
import 'screens/dashboard_screen.dart';
import 'screens/pledge_hub_screen.dart';
import 'screens/pledge_taker_screen.dart';
import 'screens/challenges_screen.dart';
import 'screens/resources_screen.dart';
import 'screens/my_pledges_screen.dart';
import 'screens/reference_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/profile_screen.dart';

const String kAppName = AppConfig.appName;
const String kAppTagline = AppConfig.tagline;

final AppStore appStore = AppStore();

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
      onGenerateRoute: (settings) {
        final store = appStore;
        switch (settings.name) {
          case '/pledge-taker':
            return FadeSlideRoute(
              settings: settings,
              page: PledgeTakerScreen(store: store, initialCategory: settings.arguments as String?),
            );
          case '/reference':
            return FadeSlideRoute(settings: settings, page: ReferenceScreen(store: store));
          case '/quiz':
            return FadeSlideRoute(settings: settings, page: QuizScreen(store: store));
          default:
            return null;
        }
      },
    );
  }
}

class PledoraEntry extends StatefulWidget {
  const PledoraEntry({super.key});

  @override
  State<PledoraEntry> createState() => _PledoraEntryState();
}

class _PledoraEntryState extends State<PledoraEntry> {
  final AppStore store = appStore;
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
    if (!_ready) return SplashScreen(onReady: () => setState(() => _ready = true));
    return _GuestGate(store: store);
  }
}

class _GuestGate extends StatelessWidget {
  final AppStore store;

  const _GuestGate({required this.store});

  @override
  Widget build(BuildContext context) {
    return AppStoreScope(
      store: store,
      child: WelcomeScreen(
        onContinue: () {
          final tab = ValueNotifier<int>(0);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => AppStoreScope(
                store: store,
                child: PledoraHome(store: store, tab: tab),
              ),
            ),
          );
        },
      ),
    );
  }
}

class PledoraHome extends StatelessWidget {
  final AppStore store;
  final ValueNotifier<int> tab;

  const PledoraHome({super.key, required this.store, required this.tab});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (context, index, _) {
        return AppShell(
          store: store,
          tabNotifier: tab,
          initialTab: index,
          pages: [
            ResponsiveCenter(child: DashboardScreen(store: store, onNavigate: (i) => tab.value = i)),
            ResponsiveCenter(child: _PledgesTab(store: store, tab: tab)),
            ResponsiveCenter(child: ChallengesScreen(store: store)),
            ResponsiveCenter(child: ResourcesScreen(store: store)),
            ResponsiveCenter(child: ProfileScreen(store: store, tabNotifier: tab)),
          ],
        );
      },
    );
  }
}

class _PledgesTab extends StatefulWidget {
  final AppStore store;
  final ValueNotifier<int> tab;

  const _PledgesTab({required this.store, required this.tab});

  @override
  State<_PledgesTab> createState() => _PledgesTabState();
}

class _PledgesTabState extends State<_PledgesTab> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabs,
          indicatorColor: AppColors.gold,
          labelColor: AppColors.deepMaroon,
          tabs: const [Tab(text: 'Take a Pledge'), Tab(text: 'My Pledges')],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              PledgeHubScreen(store: widget.store, tabNotifier: widget.tab),
              MyPledgesScreen(store: widget.store),
            ],
          ),
        ),
      ],
    );
  }
}
