import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../core/app_theme.dart';
import '../data/app_store.dart';
import '../widgets/heritage_art.dart';
import 'quiz_screen.dart';

class ProfileScreen extends StatelessWidget {
  final AppStore store;
  final ValueNotifier<int> tabNotifier;

  const ProfileScreen({super.key, required this.store, required this.tabNotifier});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(colors: [AppColors.deepMaroon, AppColors.terracotta]),
            ),
            child: Row(
              children: [
                const PledoraEmblem(size: 68, background: Color(0xFF6B241F)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Guest Guardian', style: TextStyle(color: AppColors.cream, fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      const Text('No login needed • Offline ready', style: TextStyle(color: Color(0xFFF3DEC8), fontSize: 12)),
                      const SizedBox(height: 8),
                      Text('Heritage progress ${(store.progress * 100).round()}%', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.4,
            children: [
              _StatCard(icon: Icons.volunteer_activism_outlined, label: 'Pledges', value: '${store.pledges.length}', color: AppColors.terracotta),
              _StatCard(icon: Icons.check_circle_outline, label: 'Activities', value: '${store.completedChallenges}', color: Colors.green),
              _StatCard(icon: Icons.quiz_outlined, label: 'Best Quiz', value: '${store.quizBest}/5', color: AppColors.deepMaroon),
              _StatCard(icon: Icons.menu_book_outlined, label: 'Saved Notes', value: '${store.notes.length}', color: AppColors.earthyBrown),
            ],
          ),
          const SizedBox(height: 16),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: const Icon(Icons.quiz, color: AppColors.terracotta),
            title: const Text('Cultural Awareness Quiz', style: TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => QuizScreen(store: store))),
          ),
          const SizedBox(height: 10),
          QuizHistoryCard(store: store),
          const SizedBox(height: 10),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: const Icon(Icons.palette_outlined, color: AppColors.terracotta),
            title: const Text('My Pledges', style: TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => tabNotifier.value = 1,
          ),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: const Icon(Icons.bookmark_outline, color: AppColors.terracotta),
            title: const Text('Personal Reference', style: TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).pushNamed('/reference'),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text('PLEDORA • Cultural Preservation Pledge', style: TextStyle(color: AppColors.muted, fontSize: 11)),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.18))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ),
    );
  }
}
