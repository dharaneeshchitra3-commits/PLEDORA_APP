import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../widgets/heritage_art.dart';

class WelcomeScreen extends StatelessWidget {
  final VoidCallback onContinue;

  const WelcomeScreen({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.cream, AppColors.creamDark],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),
                const PledoraEmblem(size: 128),
                const SizedBox(height: 26),
                Text(
                  'Welcome to ${AppConfig.appName}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.deepMaroon,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Become a guardian of living heritage. Take a Cultural Preservation Pledge and protect the arts, languages, festivals, monuments, food and customs that define us.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.earthyBrown, fontSize: 15, height: 1.55),
                ),
                const Spacer(),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: const [
                    _Pill(icon: Icons.palette_outlined, label: 'Traditional Arts'),
                    _Pill(icon: Icons.translate, label: 'Languages'),
                    _Pill(icon: Icons.celebration_outlined, label: 'Festivals'),
                    _Pill(icon: Icons.account_balance_outlined, label: 'Monuments'),
                    _Pill(icon: Icons.restaurant_outlined, label: 'Food'),
                    _Pill(icon: Icons.festival_outlined, label: 'Customs'),
                  ],
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onContinue,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Continue as Guest'),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'No login or registration required. Your pledges stay on your device.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Pill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.terracotta),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.earthyBrown, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
