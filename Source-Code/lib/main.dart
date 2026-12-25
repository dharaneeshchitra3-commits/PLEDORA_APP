import 'package:flutter/material.dart';

const String kAppName = 'PLEDORA';
const String kAppTagline = 'Cultural Preservation Pledge';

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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8C3B2B)),
        useMaterial3: true,
      ),
      home: const PledoraBootstrap(),
    );
  }
}

class PledoraBootstrap extends StatelessWidget {
  const PledoraBootstrap({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text(kAppName)),
    );
  }
}
