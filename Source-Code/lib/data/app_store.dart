import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../models/models.dart';
import 'api_client.dart';
import 'local_database.dart';
import 'seed_data.dart';

class AppStore extends ChangeNotifier {
  List<Pledge> pledges = [];
  List<Challenge> challenges = SeedData.challenges();
  List<Note> notes = [];
  List<QuizResult> quizResults = [];
  Set<int> bookmarks = {};

  bool _loaded = false;
  final ApiClient api;
  bool online = false;
  String? lastSyncError;

  AppStore({ApiClient? api}) : api = api ?? ApiClient();

  Future<void> load() async {
    final db = LocalDatabase.instance;
    await db.init();
    await db.seedChallengesIfEmpty();
    pledges = await db.getPledges();
    final states = await db.getChallengeStates();
    for (final c in challenges) c.done = states[c.id] ?? false;
    notes = await db.getNotes();
    bookmarks = await db.getBookmarks();
    quizResults = await db.getQuizResults();
    _loaded = true;
    notifyListeners();
    unawaited(syncFromServer());
  }

  Future<void> syncFromServer() async {
    try {
      await api.health();
      online = true;
      final remoteResources = await api.getResources();
      if (remoteResources.isNotEmpty) {
        SeedData.mergeRemoteResources(remoteResources);
      }
      lastSyncError = null;
    } on ApiException catch (e) {
      online = false;
      lastSyncError = e.message;
    } catch (_) {
      online = false;
      lastSyncError = 'Unable to reach API';
    }
    notifyListeners();
  }

  void _mirror(Future<void> Function() call) {
    if (!online) return;
    call().catchError((Object e) {
      lastSyncError = e.toString();
      online = false;
    });
  }

  Future<void> ensureLoaded() async {
    if (!_loaded) await load();
  }

  int get activePledges => pledges.where((p) => p.status != 'completed').length;
  int get completedPledges => pledges.where((p) => p.status == 'completed').length;
  int get completedChallenges => challenges.where((c) => c.done).length;
  int get quizBest => quizResults.isEmpty ? 0 : quizResults.map((r) => r.score).reduce((a, b) => a > b ? a : b);

  double get progress {
    final total = pledges.length + challenges.length + 5;
    if (total == 0) return 0;
    final done = completedPledges + completedChallenges + (quizBest > 0 ? quizBest : 0);
    return (done / total).clamp(0.0, 1.0);
  }

  Future<void> addPledge({required String category, required String title, required String commitment, String status = 'accepted'}) async {
    final now = LocalDatabase.now();
    final p = Pledge(category: category, title: title, commitment: commitment, status: status, createdAt: now, updatedAt: now);
    final id = await LocalDatabase.instance.insertPledge(p);
    pledges = await LocalDatabase.instance.getPledges();
    notifyListeners();
    _mirror(() async {
      final remote = await api.createPledge(
        category: category, title: title, commitment: commitment, status: status,
      );
      final local = pledges.where((e) => e.id == id).firstOrNull;
      final remoteId = (remote['id'] as num?)?.toInt();
      if (local != null && remoteId != null) {
        await LocalDatabase.instance.updatePledge(local.copyWith(id: remoteId));
        pledges = await LocalDatabase.instance.getPledges();
        notifyListeners();
      }
    });
  }

  Future<void> updatePledge(Pledge pledge) async {
    final updated = pledge.copyWith(updatedAt: LocalDatabase.now());
    await LocalDatabase.instance.updatePledge(updated);
    pledges = await LocalDatabase.instance.getPledges();
    notifyListeners();
    if (updated.id != null) {
      _mirror(() => api.updatePledge(updated.id!, {
            'status': updated.status,
            'title': updated.title,
            'commitment': updated.commitment,
          }));
    }
  }

  Future<void> deletePledge(int id) async {
    await LocalDatabase.instance.deletePledge(id);
    pledges = await LocalDatabase.instance.getPledges();
    notifyListeners();
    _mirror(() => api.deletePledge(id));
  }

  Future<void> toggleChallenge(int id) async {
    final c = challenges.firstWhere((e) => e.id == id);
    c.done = !c.done;
    await LocalDatabase.instance.setChallengeDone(id, c.done);
    notifyListeners();
    _mirror(() => api.setActivity(id, c.done));
  }

  Future<void> addNote(String title, String body) async {
    await LocalDatabase.instance.insertNote(Note(title: title, body: body, createdAt: LocalDatabase.now()));
    notes = await LocalDatabase.instance.getNotes();
    notifyListeners();
  }

  Future<void> deleteNote(int id) async {
    await LocalDatabase.instance.deleteNote(id);
    notes = await LocalDatabase.instance.getNotes();
    notifyListeners();
  }

  Future<void> toggleBookmark(int resourceId) async {
    final on = !bookmarks.contains(resourceId);
    await LocalDatabase.instance.setBookmark(resourceId, on);
    if (on) bookmarks.add(resourceId); else bookmarks.remove(resourceId);
    notifyListeners();
  }

  Future<void> saveQuizResult(int score, int total) async {
    await LocalDatabase.instance.addQuizResult(QuizResult(score: score, total: total, takenAt: LocalDatabase.now()));
    quizResults = await LocalDatabase.instance.getQuizResults();
    notifyListeners();
    _mirror(() => api.submitQuizResult(score, total));
  }
}

class AppStoreScope extends InheritedNotifier<AppStore> {
  const AppStoreScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);

  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStoreScope>()!.notifier!;
}
