import 'flashcard.dart';

class Attempt {
  final DateTime date;
  final List<bool> results;

  const Attempt({required this.date, required this.results});

  int get correctCount => results.where((r) => r).length;
  int get incorrectCount => results.length - correctCount;

  /// Relit une session écrite par [toJson]. Lève une [FormatException] si
  /// le JSON n'a pas la bonne forme.
  factory Attempt.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'date': String date, 'results': List<dynamic> results} => Attempt(
        date: DateTime.parse(date),
        results: List<bool>.from(results),
      ),
      _ => throw FormatException('Session invalide', json),
    };
  }

  /// La date est écrite au format ISO 8601 (« 2026-12-18T13:54:00.000 ») :
  /// le JSON ne connaît pas les dates, seulement le texte et les nombres.
  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'results': results,
  };
}

class Course {
  final String id;
  final String name;
  final List<Flashcard> flashcards;
  final List<Attempt> attempts;

  const Course({
    required this.id,
    required this.name,
    required this.flashcards,
    this.attempts = const [],
  });

  /// Copie du cours avec certains champs changés : on ne modifie jamais
  /// un cours existant, on en crée une nouvelle version.
  Course copyWith({
    String? name,
    List<Flashcard>? flashcards,
    List<Attempt>? attempts,
  }) {
    return Course(
      id: id,
      name: name ?? this.name,
      flashcards: flashcards ?? this.flashcards,
      attempts: attempts ?? this.attempts,
    );
  }

  /// Relit un cours écrit par [toJson], avec ses cartes et ses sessions.
  /// Lève une [FormatException] si le JSON n'a pas la bonne forme.
  factory Course.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': String id,
        'name': String name,
        'flashcards': List<dynamic> flashcards,
        'attempts': List<dynamic> attempts,
      } =>
        Course(
          id: id,
          name: name,
          flashcards: [
            for (final card in flashcards)
              Flashcard.fromJson(card as Map<String, dynamic>),
          ],
          attempts: [
            for (final attempt in attempts)
              Attempt.fromJson(attempt as Map<String, dynamic>),
          ],
        ),
      _ => throw FormatException('Cours invalide', json),
    };
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'flashcards': [for (final card in flashcards) card.toJson()],
    'attempts': [for (final attempt in attempts) attempt.toJson()],
  };
}
