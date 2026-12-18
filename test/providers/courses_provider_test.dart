import 'package:bristol_app/data/courses_storage.dart';
import 'package:bristol_app/models/course.dart';
import 'package:bristol_app/models/flashcard.dart';
import 'package:bristol_app/providers/courses_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Un cours minimal pour les tests : seuls l'id et les sessions comptent.
Course course(String id, {List<Attempt> attempts = const []}) {
  return Course(
    id: id,
    name: 'Cours $id',
    flashcards: const [Flashcard(question: 'Question', answer: 'Réponse')],
    attempts: attempts,
  );
}

/// Une session de révision terminée il y a [days] jours.
Attempt attempt(int days, List<bool> results) {
  final date = DateTime.now().subtract(Duration(days: days));
  return Attempt(date: date, results: results);
}

void main() {
  // Chaque test a son propre conteneur, donc son propre état : les tests ne
  // dépendent jamais les uns des autres.
  late ProviderContainer container;
  late CoursesNotifier notifier;

  setUp(() {
    container = ProviderContainer();
    notifier = container.read(coursesProvider.notifier);
  });

  tearDown(() => container.dispose());

  group('CoursesNotifier', () {
    test('commence sans aucun cours', () {
      expect(container.read(coursesProvider), isEmpty);
    });

    test('ajoute, renomme puis supprime un cours', () {
      notifier.add(course('a'));
      notifier.rename('a', 'Photosynthèse');
      expect(container.read(coursesProvider).single.name, 'Photosynthèse');

      notifier.delete('a');
      expect(container.read(coursesProvider), isEmpty);
    });

    test('enregistre une session sans toucher aux autres cours', () {
      final other = course('b');
      notifier
        ..add(course('a'))
        ..add(other);

      notifier.recordAttempt('a', attempt(0, [true, false]));

      final courses = container.read(coursesProvider);
      expect(courses.first.attempts, hasLength(1));
      // Pas une copie : exactement le même objet qu'avant.
      expect(courses.last, same(other));
    });

    test('reset vide la liste', () {
      notifier
        ..add(course('a'))
        ..add(course('b'));
      notifier.reset();
      expect(container.read(coursesProvider), isEmpty);
    });
  });

  test('courseByIdProvider renvoie null pour un cours supprimé', () {
    notifier.add(course('a'));
    expect(container.read(courseByIdProvider('a'))?.id, 'a');

    notifier.delete('a');
    expect(container.read(courseByIdProvider('a')), isNull);
  });

  group('courseToReviewProvider', () {
    test('propose en priorité un cours jamais révisé', () {
      notifier
        ..add(
          course(
            'ancien',
            attempts: [
              attempt(10, [true]),
            ],
          ),
        )
        ..add(course('nouveau'));
      expect(container.read(courseToReviewProvider)?.id, 'nouveau');
    });

    test('sinon, celui révisé il y a le plus longtemps', () {
      notifier
        ..add(
          course(
            'recent',
            attempts: [
              attempt(1, [true]),
            ],
          ),
        )
        ..add(
          course(
            'oublie',
            attempts: [
              attempt(9, [true]),
            ],
          ),
        );
      expect(container.read(courseToReviewProvider)?.id, 'oublie');
    });
  });

  group('sauvegarde', () {
    test('démarre avec les cours lus au lancement', () {
      final container = ProviderContainer(
        overrides: [
          initialCoursesProvider.overrideWithValue([course('a')]),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(coursesProvider).single.id, 'a');
    });

    test('sauvegarde la liste après chaque modification', () {
      final storage = InMemoryCoursesStorage();
      final container = ProviderContainer(
        overrides: [coursesStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);
      final notifier = container.read(coursesProvider.notifier);

      notifier.add(course('a'));
      notifier.rename('a', 'Réseaux');
      expect(storage.saved.single.name, 'Réseaux');

      notifier.reset();
      expect(storage.saved, isEmpty);
    });
  });

  group('weeklyStatsProvider', () {
    test('ne compte que les 7 derniers jours', () {
      notifier.add(
        course(
          'a',
          attempts: [
            attempt(10, [false, false]), // trop ancienne : ignorée
            attempt(2, [true, true, false]),
          ],
        ),
      );

      final stats = container.read(weeklyStatsProvider);
      expect(stats.sessions, 1);
      expect(stats.successRate, closeTo(2 / 3, 0.001));
    });

    test("n'invente pas de taux de réussite sans session", () {
      expect(container.read(weeklyStatsProvider).successRate, isNull);
    });
  });
}
