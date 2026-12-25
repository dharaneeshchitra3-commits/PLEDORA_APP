import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../data/app_store.dart';

class OfflineStatusPill extends StatelessWidget {
  final AppStore store;

  const OfflineStatusPill({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: store.online ? Colors.green.shade900 : AppColors.earthyBrown,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(store.online ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                size: 13, color: AppColors.cream),
            const SizedBox(width: 5),
            Text(store.online ? 'Live' : 'Offline',
                style: const TextStyle(fontSize: 10, color: AppColors.cream, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
