import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../core/responsive.dart';
import '../data/app_store.dart';
import '../data/seed_data.dart';
import '../widgets/heritage_banner.dart';

class DashboardScreen extends StatelessWidget {
  final AppStore store;
  final void Function(int index) onNavigate;

  const DashboardScreen({super.key, required this.store, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final progress = (store.progress * 100).round();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            _HeroBanner(progress: progress, store: store),
            const SizedBox(height: 14),
            HeritageBannerCard(
              title: 'Living Heritage',
              subtitle: 'Explore the traditions that connect us — tap to take a pledge',
              onTap: () => onNavigate(1),
            ),
            const SizedBox(height: 18),
            _SectionTitle(title: 'Today\'s Preservation Message', icon: Icons.auto_stories_outlined),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Heritage is not behind glass — it lives when we speak our languages, cook our grandmothers\' recipes, and teach our children the stories. Today, add one small act of care to your pledge.',
                  style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.ink),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const _SectionTitle(title: 'Daily Pledge Highlight', icon: Icons.volunteer_activism_outlined),
            Card(
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: AppColors.terracotta, child: Icon(Icons.palette, color: Colors.white)),
                title: const Text('Traditional Arts', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Learn and support one traditional art form each month.'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.terracotta),
                onTap: () => onNavigate(1),
              ),
            ),
            const SizedBox(height: 14),
            const _SectionTitle(title: 'Quick Activities', icon: Icons.bolt_outlined),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: Responsive.gridColumns(context),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.45,
              children: [
                _QuickCard(icon: Icons.assignment_turned_in_outlined, label: 'Challenges', count: '${store.completedChallenges}/${store.challenges.length}', color: AppColors.terracotta, onTap: () => onNavigate(2)),
                _QuickCard(icon: Icons.bookmark_border, label: 'Bookmarks', count: '${store.bookmarks.length}', color: AppColors.deepMaroon, onTap: () => onNavigate(3)),
                _QuickCard(icon: Icons.quiz_outlined, label: 'Awareness Quiz', count: '${store.quizResults.length} tries', color: AppColors.earthyBrown, onTap: () => onNavigate(4)),
                _QuickCard(icon: Icons.notes_outlined, label: 'My Notes', count: '${store.notes.length}', color: AppColors.maroonLight, onTap: () => onNavigate(3)),
              ],
            ),
            const SizedBox(height: 14),
            const _SectionTitle(title: 'Explore Heritage Categories', icon: Icons.explore_outlined),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: SeedData.categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final cat = SeedData.categories[i];
                  return GestureDetector(
                    onTap: () => onNavigate(1),
                    child: Container(
                      width: 132,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(SeedData.iconFor(SeedData.resources[i].icon), color: AppColors.terracotta),
                          const Spacer(),
                          Text(cat, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.deepMaroon)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final int progress;
  final AppStore store;

  const _HeroBanner({required this.progress, required this.store});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(colors: [AppColors.deepMaroon, AppColors.earthyBrown]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Namaste, Guardian', style: TextStyle(color: AppColors.gold, fontSize: 13, letterSpacing: 1)),
          const SizedBox(height: 6),
          const Text('Your Heritage Journey', style: TextStyle(color: AppColors.cream, fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('${store.activePledges} active pledges  •  ${store.completedChallenges} challenges done',
              style: const TextStyle(color: Color(0xFFEBD5C0), fontSize: 12)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress / 100,
                    minHeight: 8,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text('$progress%', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.terracotta),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.deepMaroon)),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String count;
  final Color color;
  final VoidCallback onTap;

  const _QuickCard({required this.icon, required this.label, required this.count, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.18))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const Spacer(),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.ink)),
            Text(count, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
