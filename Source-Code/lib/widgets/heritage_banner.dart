import 'package:flutter/material.dart';
import '../core/app_config.dart';

class HeritageBannerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const HeritageBannerCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          image: const DecorationImage(
            image: AssetImage('assets/images/heritage_banner.png'),
            fit: BoxFit.cover,
          ),
          boxShadow: [
            BoxShadow(color: AppColors.deepMaroon.withValues(alpha: 0.18), blurRadius: 16, offset: const Offset(0, 8)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(title, style: const TextStyle(color: AppColors.cream, fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Color(0xFFF3DEC8), fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
