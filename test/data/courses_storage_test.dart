import 'dart:io';

import 'package:bristol_app/data/courses_storage.dart';
import 'package:bristol_app/models/course.dart';
import 'package:bristol_app/models/flashcard.dart';
import 'package:flutter_test/flutter_test.dart';

Course course(String id) {
  return Course(
    id: id,
    name: 'Cours $id',
    flashcards: const [Flashcard(question: 'Question', answer: 'Réponse')],
    attempts: [
      Attempt(date: DateTime(2026, 12, 18), results: const [true]),
    ],
  );
}

void main() {
  // Chaque test écrit dans son propre dossier temporaire, supprimé à la fin.
  late Directory directory;
  late File file;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('bristol_test_');
    file = File('${directory.path}/courses.json');
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test("sans fichier, il n'y a aucun cours", () async {
    expect(await FileCoursesStorage(file).load(), isEmpty);
  });

  test('relit au lancement suivant les cours sauvegardés', () async {
    await FileCoursesStorage(file).save([course('a'), course('b')]);

    // Un nouvel objet, comme après un redémarrage de l'app.
    final loaded = await FileCoursesStorage(file).load();
    expect(loaded.map((c) => c.id), ['a', 'b']);
    expect(loaded.first.attempts.single.results, [true]);
  });

  test('garde la dernière version après des sauvegardes rapides', () async {
    final storage = FileCoursesStorage(file);
    // Lancées sans attendre, comme deux modifications coup sur coup.
    final first = storage.save([course('a')]);
    final second = storage.save([course('a'), course('b')]);
    await Future.wait([first, second]);

    expect(await storage.load(), hasLength(2));
  });

  test('un fichier abîmé est mis de côté au lieu de faire planter', () async {
    file.writeAsStringSync("{ ceci n'est pas du JSON");

    expect(await FileCoursesStorage(file).load(), isEmpty);
    expect(File('${file.path}.corrupt').existsSync(), isTrue);
  });

  test("un fichier d'une version inconnue n'est pas lu", () async {
    file.writeAsStringSync('{"version": 99, "courses": []}');
    expect(await FileCoursesStorage(file).load(), isEmpty);
  });
}
