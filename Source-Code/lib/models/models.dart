class Pledge {
  final int? id;
  final String category;
  final String title;
  final String commitment;
  final String status;
  final String createdAt;
  final String updatedAt;

  const Pledge({
    this.id,
    required this.category,
    required this.title,
    required this.commitment,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'category': category,
        'title': title,
        'commitment': commitment,
        'status': status,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory Pledge.fromMap(Map<String, Object?> map) => Pledge(
        id: map['id'] as int?,
        category: map['category'] as String,
        title: map['title'] as String,
        commitment: map['commitment'] as String,
        status: map['status'] as String,
        createdAt: map['created_at'] as String,
        updatedAt: map['updated_at'] as String,
      );

  Pledge copyWith({int? id, String? status, String? commitment, String? title, String? updatedAt}) => Pledge(
        id: id ?? this.id,
        category: category,
        title: title ?? this.title,
        commitment: commitment ?? this.commitment,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

class CulturalResource {
  final int id;
  final String category;
  final String title;
  final String summary;
  final String detail;
  final String region;
  final IconName icon;

  const CulturalResource({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.detail,
    required this.region,
    required this.icon,
  });
}

enum IconName { palette, language, festival, monument, food, custom }

class Challenge {
  final int id;
  final String title;
  final String description;
  final String cadence;
  final String category;
  bool done;

  Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.cadence,
    required this.category,
    this.done = false,
  });
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  const QuizQuestion(this.question, this.options, this.answerIndex, this.explanation);
}

class QuizResult {
  final int? id;
  final int score;
  final int total;
  final String takenAt;

  const QuizResult({this.id, required this.score, required this.total, required this.takenAt});
}

class Note {
  final int? id;
  final String title;
  final String body;
  final String createdAt;

  const Note({this.id, required this.title, required this.body, required this.createdAt});
}
