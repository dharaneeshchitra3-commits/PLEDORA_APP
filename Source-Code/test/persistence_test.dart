import 'package:flutter_test/flutter_test.dart';
import 'package:pledora/data/app_store.dart';
import 'package:pledora/data/api_client.dart';
import 'package:pledora/data/local_database.dart';
import 'package:pledora/models/models.dart';

class _OfflineApi extends ApiClient {
  _OfflineApi() : super(timeout: const Duration(milliseconds: 1));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LocalDatabase initializes and stores pledges across reads', () async {
    final db = LocalDatabase.instance;
    await db.init();
    await db.seedChallengesIfEmpty();
    final before = (await db.getPledges()).length;
    await db.insertPledge(const Pledge(
      category: 'Languages',
      title: 'Mother Tongue',
      commitment: 'Speak daily',
      status: 'accepted',
      createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
    ));
    final after = await db.getPledges();
    expect(after.length, before + 1);
    expect(after.first.commitment, 'Speak daily');
    expect((await db.getChallengeStates()).length, greaterThan(0));
  });

  test('AppStore persists notes, bookmarks, challenges and quiz results', () async {
    final store = AppStore(api: _OfflineApi());
    await store.load();
    final noteCount = store.notes.length;
    await store.addNote('Folk tale', 'A story from my grandmother');
    expect(store.notes.length, noteCount + 1);
    expect(store.notes.first.body, 'A story from my grandmother');

    await store.toggleBookmark(3);
    expect(store.bookmarks.contains(3), isTrue);

    final challenge = store.challenges.first;
    final wasDone = challenge.done;
    await store.toggleChallenge(challenge.id);
    expect(challenge.done, !wasDone);

    final tries = store.quizResults.length;
    await store.saveQuizResult(4, 5);
    expect(store.quizResults.length, tries + 1);
    expect(store.quizBest, greaterThanOrEqualTo(4));
  });
}
