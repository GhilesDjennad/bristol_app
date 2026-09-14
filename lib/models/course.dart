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
}
