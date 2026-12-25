import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../data/app_store.dart';
import '../data/seed_data.dart';

class PledgeHubScreen extends StatelessWidget {
  final AppStore store;
  final ValueNotifier<int> tabNotifier;

  const PledgeHubScreen({super.key, required this.store, required this.tabNotifier});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [AppColors.terracotta, AppColors.deepMaroon]),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('The Cultural Preservation Pledge', style: TextStyle(color: AppColors.cream, fontSize: 20, fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text('Choose a heritage pillar, personalize your commitment, and become a daily guardian of living culture.',
                    style: TextStyle(color: Color(0xFFF7E5D2), fontSize: 13, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Six Pillars of Heritage', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.deepMaroon)),
                TextButton.icon(
                  onPressed: () => tabNotifier.value = 4,
                  icon: const Icon(Icons.list_alt, size: 16),
                  label: const Text('My Pledges'),
                ),
              ],
            ),
          ),
          ...SeedData.categories.asMap().entries.map((entry) {
            final i = entry.key;
            final cat = entry.value;
            final taken = store.pledges.any((p) => p.category == cat);
            final icon = SeedData.iconFor(SeedData.resources[i].icon);
            return Card(
              child: ListTile(
                leading: CircleAvatar(backgroundColor: AppColors.creamDark, child: Icon(icon, color: AppColors.terracotta)),
                title: Text(cat, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.deepMaroon)),
                subtitle: Text(SeedData.categoryDescriptions[cat] ?? ''),
                trailing: taken
                    ? const Icon(Icons.verified_rounded, color: Colors.green)
                    : const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.terracotta),
                onTap: () => Navigator.of(context).pushNamed('/pledge-taker', arguments: cat),
              ),
            );
          }),
        ],
      ),
    );
  }
}
