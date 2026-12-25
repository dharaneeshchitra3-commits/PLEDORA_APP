import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../data/app_store.dart';
import '../models/models.dart';

class ChallengesScreen extends StatelessWidget {
  final AppStore store;

  const ChallengesScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final daily = store.challenges.where((c) => c.cadence == 'Daily').toList();
        final weekly = store.challenges.where((c) => c.cadence == 'Weekly').toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(colors: [AppColors.deepMaroon, AppColors.earthyBrown]),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Preservation Challenges', style: TextStyle(color: AppColors.cream, fontSize: 20, fontWeight: FontWeight.w800)),
                        SizedBox(height: 6),
                        Text('Small daily actions protect living heritage across generations.',
                            style: TextStyle(color: Color(0xFFEBD5C0), fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Text('${store.completedChallenges}/${store.challenges.length}',
                          style: const TextStyle(color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.w800)),
                      const Text('done', style: TextStyle(color: AppColors.cream, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const _GroupHeader('Daily Challenges', Icons.today_outlined),
            ...daily.map((c) => _ChallengeTile(challenge: c, store: store)),
            const SizedBox(height: 10),
            const _GroupHeader('Weekly Challenges', Icons.calendar_month_outlined),
            ...weekly.map((c) => _ChallengeTile(challenge: c, store: store)),
          ],
        );
      },
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _GroupHeader(this.title, this.icon);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(children: [
        Icon(icon, size: 18, color: AppColors.terracotta),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.deepMaroon)),
      ]),
    );
  }
}

class _ChallengeTile extends StatelessWidget {
  final Challenge challenge;
  final AppStore store;

  const _ChallengeTile({required this.challenge, required this.store});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: CheckboxListTile(
        value: challenge.done,
        onChanged: (_) => store.toggleChallenge(challenge.id),
        activeColor: AppColors.terracotta,
        checkColor: Colors.white,
        secondary: CircleAvatar(
          backgroundColor: challenge.done ? AppColors.terracotta : AppColors.creamDark,
          child: Icon(challenge.done ? Icons.check_rounded : Icons.task_alt_outlined,
              color: challenge.done ? Colors.white : AppColors.earthyBrown),
        ),
        title: Text(challenge.title,
            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink,
                decoration: challenge.done ? TextDecoration.lineThrough : null)),
        subtitle: Text('${challenge.category}  •  ${challenge.description}'),
      ),
    );
  }
}
