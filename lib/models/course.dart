import 'flashcard.dart';

class Attempt {
  final DateTime date;
  final List<bool> results;

  const Attempt({required this.date, required this.results});

  int get correctCount => results.where((r) => r).length;
  int get incorrectCount => results.length - correctCount;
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
}
