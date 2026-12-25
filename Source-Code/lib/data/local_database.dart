import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';
import 'seed_data.dart';

class LocalDatabase {
  static final LocalDatabase instance = LocalDatabase._();
  LocalDatabase._();

  Database? _db;
  bool _unsupported = false;

  final List<Pledge> _memPledges = [];
  final Map<int, bool> _memChallenges = {};
  final List<Note> _memNotes = [];
  final Set<int> _memBookmarks = {};
  final List<QuizResult> _memQuiz = [];

  Future<void> init() async {
    if (_db != null || _unsupported) return;
    try {
      final dir = await getDatabasesPath();
      _db = await openDatabase(
        p.join(dir, 'pledora.db'),
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''CREATE TABLE IF NOT EXISTS pledges (
            id INTEGER PRIMARY KEY AUTOINCREMENT, category TEXT, title TEXT,
            commitment TEXT, status TEXT, created_at TEXT, updated_at TEXT)''');
          await db.execute('''CREATE TABLE IF NOT EXISTS challenges (
            id INTEGER PRIMARY KEY, done INTEGER NOT NULL DEFAULT 0, date_key TEXT)''');
          await db.execute('''CREATE TABLE IF NOT EXISTS notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, body TEXT, created_at TEXT)''');
          await db.execute('''CREATE TABLE IF NOT EXISTS bookmarks (
            resource_id INTEGER PRIMARY KEY, created_at TEXT)''');
          await db.execute('''CREATE TABLE IF NOT EXISTS quiz_results (
            id INTEGER PRIMARY KEY AUTOINCREMENT, score INTEGER, total INTEGER, taken_at TEXT)''');
        },
      );
    } catch (_) {
      _unsupported = true;
    }
  }

  Future<List<Pledge>> getPledges() async {
    if (_db == null) return List.unmodifiable(_memPledges);
    final rows = await _db!.query('pledges', orderBy: 'id DESC');
    return rows.map(Pledge.fromMap).toList();
  }

  Future<int> insertPledge(Pledge pledge) async {
    if (_db == null) {
      _memPledges.insert(0, Pledge(id: _memPledges.length + 1, category: pledge.category, title: pledge.title,
          commitment: pledge.commitment, status: pledge.status, createdAt: pledge.createdAt, updatedAt: pledge.updatedAt));
      return _memPledges.first.id!;
    }
    return _db!.insert('pledges', pledge.toMap()..remove('id'));
  }

  Future<void> updatePledge(Pledge pledge) async {
    if (_db == null) {
      final i = _memPledges.indexWhere((e) => e.id == pledge.id);
      if (i >= 0) _memPledges[i] = pledge;
      return;
    }
    await _db!.update('pledges', pledge.toMap()..remove('id'), where: 'id = ?', whereArgs: [pledge.id]);
  }

  Future<void> deletePledge(int id) async {
    if (_db == null) {
      _memPledges.removeWhere((e) => e.id == id);
      return;
    }
    await _db!.delete('pledges', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<int, bool>> getChallengeStates() async {
    if (_db == null) return Map.from(_memChallenges);
    final rows = await _db!.query('challenges');
    return {for (final r in rows) r['id'] as int: (r['done'] as int) == 1};
  }

  Future<void> setChallengeDone(int id, bool done) async {
    if (_db == null) {
      _memChallenges[id] = done;
      return;
    }
    await _db!.insert('challenges', {'id': id, 'done': done ? 1 : 0, 'date_key': _today()},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Note>> getNotes() async {
    if (_db == null) return List.unmodifiable(_memNotes);
    final rows = await _db!.query('notes', orderBy: 'id DESC');
    return rows.map((r) => Note(id: r['id'] as int, title: r['title'] as String,
        body: r['body'] as String, createdAt: r['created_at'] as String)).toList();
  }

  Future<int> insertNote(Note note) async {
    if (_db == null) {
      _memNotes.insert(0, Note(id: _memNotes.length + 1, title: note.title, body: note.body, createdAt: note.createdAt));
      return _memNotes.first.id!;
    }
    return _db!.insert('notes', {'title': note.title, 'body': note.body, 'created_at': note.createdAt});
  }

  Future<void> deleteNote(int id) async {
    if (_db == null) {
      _memNotes.removeWhere((e) => e.id == id);
      return;
    }
    await _db!.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<Set<int>> getBookmarks() async {
    if (_db == null) return Set.from(_memBookmarks);
    final rows = await _db!.query('bookmarks');
    return rows.map((r) => r['resource_id'] as int).toSet();
  }

  Future<void> setBookmark(int resourceId, bool on) async {
    if (_db == null) {
      if (on) _memBookmarks.add(resourceId); else _memBookmarks.remove(resourceId);
      return;
    }
    if (on) {
      await _db!.insert('bookmarks', {'resource_id': resourceId, 'created_at': _today()},
          conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await _db!.delete('bookmarks', where: 'resource_id = ?', whereArgs: [resourceId]);
    }
  }

  Future<List<QuizResult>> getQuizResults() async {
    if (_db == null) return List.unmodifiable(_memQuiz);
    final rows = await _db!.query('quiz_results', orderBy: 'id DESC');
    return rows.map((r) => QuizResult(id: r['id'] as int, score: r['score'] as int,
        total: r['total'] as int, takenAt: r['taken_at'] as String)).toList();
  }

  Future<void> addQuizResult(QuizResult result) async {
    if (_db == null) {
      _memQuiz.insert(0, QuizResult(id: _memQuiz.length + 1, score: result.score, total: result.total, takenAt: result.takenAt));
      return;
    }
    await _db!.insert('quiz_results', {'score': result.score, 'total': result.total, 'taken_at': result.takenAt});
  }

  static String _today() => DateTime.now().toIso8601String().substring(0, 10);
  static String now() => DateTime.now().toIso8601String();

  Future<void> seedChallengesIfEmpty() async {
    final states = await getChallengeStates();
    for (final c in SeedData.challenges()) {
      if (!states.containsKey(c.id)) await setChallengeDone(c.id, false);
    }
  }
}
