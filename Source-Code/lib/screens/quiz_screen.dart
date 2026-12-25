import 'package:flutter/material.dart';
import '../core/app_config.dart';
import '../data/app_store.dart';
import '../data/seed_data.dart';
import '../models/models.dart';

class QuizScreen extends StatefulWidget {
  final AppStore store;

  const QuizScreen({super.key, required this.store});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _finished = false;

  QuizQuestion get _q => SeedData.quizQuestions[_index];

  void _answer(int i) {
    if (_selected != null) return;
    setState(() {
      _selected = i;
      if (i == _q.answerIndex) _score++;
    });
  }

  void _next() async {
    if (_selected == null) return;
    if (_index + 1 < SeedData.quizQuestions.length) {
      setState(() {
        _index++;
        _selected = null;
      });
    } else {
      await widget.store.saveQuizResult(_score, SeedData.quizQuestions.length);
      if (mounted) setState(() => _finished = true);
    }
  }

  void _restart() => setState(() {
        _index = 0;
        _score = 0;
        _selected = null;
        _finished = false;
      });

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events_outlined, size: 72, color: AppColors.gold),
              const SizedBox(height: 14),
              const Text('Quiz Complete!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.deepMaroon)),
              const SizedBox(height: 8),
              Text('You scored $_score / ${SeedData.quizQuestions.length}',
                  style: const TextStyle(fontSize: 18, color: AppColors.terracotta, fontWeight: FontWeight.w700)),
              const SizedBox(height: 24),
              ElevatedButton.icon(onPressed: _restart, icon: const Icon(Icons.refresh), label: const Text('Try Again')),
              const SizedBox(height: 8),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Profile')),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        LinearProgressIndicator(
          value: (_index + 1) / SeedData.quizQuestions.length,
          backgroundColor: AppColors.creamDark,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.terracotta),
          minHeight: 8,
        ),
        const SizedBox(height: 8),
        Text('Question ${_index + 1} of ${SeedData.quizQuestions.length}   •   Score: $_score',
            style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        const SizedBox(height: 18),
        Text(_q.question, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.deepMaroon)),
        const SizedBox(height: 16),
        ..._q.options.asMap().entries.map((e) {
          final correct = e.key == _q.answerIndex;
          final chosen = _selected == e.key;
          Color? tileColor;
          if (_selected != null) {
            if (correct) tileColor = Colors.green.shade50;
            else if (chosen) tileColor = Colors.red.shade50;
          }
          return Card(
            color: tileColor,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: correct && _selected != null
                    ? Colors.green
                    : chosen
                        ? Colors.red
                        : AppColors.creamDark,
                child: Text(String.fromCharCode(65 + e.key),
                    style: TextStyle(color: (correct && _selected != null) || chosen ? Colors.white : AppColors.earthyBrown)),
              ),
              title: Text(e.value),
              onTap: () => _answer(e.key),
            ),
          );
        }),
        if (_selected != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.creamDark, borderRadius: BorderRadius.circular(14)),
            child: Text('Explanation: ${_q.explanation}', style: const TextStyle(fontSize: 13, color: AppColors.ink)),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _next,
              child: Text(_index + 1 < SeedData.quizQuestions.length ? 'Next Question' : 'Finish Quiz'),
            ),
          ),
        ],
      ],
    );
  }
}

class QuizHistoryCard extends StatelessWidget {
  final AppStore store;

  const QuizHistoryCard({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quiz History', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.deepMaroon)),
            const SizedBox(height: 8),
            if (store.quizResults.isEmpty)
              const Text('Take the Cultural Awareness Quiz to see your history.', style: TextStyle(color: AppColors.muted, fontSize: 12))
            else
              ...store.quizResults.take(5).map((r) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${r.score}/${r.total} correct', style: const TextStyle(fontSize: 13)),
                        Text(r.takenAt.substring(0, 10), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
