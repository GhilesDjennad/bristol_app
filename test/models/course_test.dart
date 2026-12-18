import 'dart:convert';

import 'package:bristol_app/models/course.dart';
import 'package:bristol_app/models/flashcard.dart';
import 'package:flutter_test/flutter_test.dart';

/// Écrit en JSON puis relit, exactement comme le fera le fichier de
/// sauvegarde : jsonEncode produit le texte, jsonDecode le relit.
Map<String, dynamic> throughJson(Map<String, dynamic> json) {
  return jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
}

void main() {
  final course = Course(
    id: 'osi',
    name: 'Modèle OSI',
    flashcards: const [
      Flashcard(question: 'Couche 3 ?', answer: 'Réseau'),
      Flashcard(question: 'Couche 4 ?', answer: 'Transport'),
    ],
    attempts: [
      Attempt(
        date: DateTime(2026, 12, 17, 14, 5),
        results: const [true, false],
      ),
    ],
  );

  test('un cours écrit puis relu en JSON est identique', () {
    final copy = Course.fromJson(throughJson(course.toJson()));

    expect(copy.id, course.id);
    expect(copy.name, course.name);
    expect(copy.flashcards.last.answer, 'Transport');
    expect(copy.attempts.single.date, course.attempts.single.date);
    expect(copy.attempts.single.results, [true, false]);
    // Vérification globale : la copie redonne exactement le même JSON.
    expect(copy.toJson(), course.toJson());
  });

  test('un cours jamais révisé garde une liste de sessions vide', () {
    const fresh = Course(id: 'a', name: 'Nouveau', flashcards: []);
    expect(Course.fromJson(throughJson(fresh.toJson())).attempts, isEmpty);
  });

  test('un JSON incomplet ou mal typé est refusé', () {
    expect(() => Course.fromJson({'id': 'a'}), throwsFormatException);
    expect(
      () => Flashcard.fromJson({'question': 'Q ?', 'answer': 42}),
      throwsFormatException,
    );
  });
}
