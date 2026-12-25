import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../widgets/heritage_art.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onReady;

  const SplashScreen({super.key, required this.onReady});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<double> _rotate;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.6, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _rotate = Tween<double>(begin: 0, end: 0.35).animate(_controller);
    _controller.forward();
    _timer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) widget.onReady();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.deepMaroon, AppColors.earthyBrown, AppColors.terracotta],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RotationTransition(
                  turns: _rotate,
                  child: ScaleTransition(scale: _scale, child: const PledoraEmblem(size: 140)),
                ),
                const SizedBox(height: 28),
                const Text(
                  'PLEDORA',
                  style: TextStyle(fontSize: 42, fontWeight: FontWeight.w800, letterSpacing: 8, color: AppColors.cream),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Cultural Preservation Pledge',
                  style: TextStyle(fontSize: 15, letterSpacing: 2, color: AppColors.gold),
                ),
                const SizedBox(height: 40),
                const SizedBox(
                  width: 160,
                  child: LinearProgressIndicator(
                    backgroundColor: Colors.white24,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
                    minHeight: 3,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Safeguarding heritage, one pledge at a time',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFF1DCC6), fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
