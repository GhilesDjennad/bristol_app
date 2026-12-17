import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';

/// Source unique des cours de l'application.
///
/// Les écrans lisent la liste avec `ref.watch(coursesProvider)` et la
/// modifient avec `ref.read(coursesProvider.notifier).add(...)`.
/// L'état est une liste immuable : chaque modification crée une nouvelle
/// liste, et c'est ce changement qui prévient les écrans qui l'observent.
class CoursesNotifier extends Notifier<List<Course>> {
  @override
  List<Course> build() => const [];

  void add(Course course) {
    state = [...state, course];
  }

  void recordAttempt(String courseId, Attempt attempt) {
    _update(
      courseId,
      (course) => course.copyWith(attempts: [...course.attempts, attempt]),
    );
  }

  void rename(String courseId, String newName) {
    _update(courseId, (course) => course.copyWith(name: newName));
  }

  void delete(String courseId) {
    state = [
      for (final course in state)
        if (course.id != courseId) course,
    ];
  }

  void reset() {
    state = const [];
  }

  /// Remplace un cours par sa version modifiée, sans toucher aux autres.
  void _update(String courseId, Course Function(Course) change) {
    state = [
      for (final course in state)
        if (course.id == courseId) change(course) else course,
    ];
  }
}

final coursesProvider = NotifierProvider<CoursesNotifier, List<Course>>(
  CoursesNotifier.new,
);

/// Un cours à partir de son id, ou `null` s'il a été supprimé.
final courseByIdProvider = Provider.family<Course?, String>((ref, courseId) {
  for (final course in ref.watch(coursesProvider)) {
    if (course.id == courseId) return course;
  }
  return null;
});

/// Le cours à mettre en avant sur l'accueil : d'abord un cours jamais
/// révisé, sinon celui dont la dernière révision est la plus ancienne.
final courseToReviewProvider = Provider<Course?>((ref) {
  final courses = ref.watch(coursesProvider);
  if (courses.isEmpty) return null;

  for (final course in courses) {
    if (course.attempts.isEmpty) return course;
  }
  return courses.reduce(
    (a, b) => a.attempts.last.date.isBefore(b.attempts.last.date) ? a : b,
  );
});

/// Les chiffres de la semaine affichés sur l'accueil.
class WeeklyStats {
  const WeeklyStats({required this.sessions, required this.successRate});

  /// Sessions de révision terminées ces 7 derniers jours.
  final int sessions;

  /// Réussite moyenne de ces sessions, entre 0 et 1 ; `null` sans session.
  final double? successRate;
}

final weeklyStatsProvider = Provider<WeeklyStats>((ref) {
  final since = DateTime.now().subtract(const Duration(days: 7));
  final attempts = [
    for (final course in ref.watch(coursesProvider))
      for (final attempt in course.attempts)
        if (attempt.date.isAfter(since)) attempt,
  ];

  final answered = attempts.fold<int>(0, (sum, a) => sum + a.results.length);
  final correct = attempts.fold<int>(0, (sum, a) => sum + a.correctCount);

  return WeeklyStats(
    sessions: attempts.length,
    successRate: answered == 0 ? null : correct / answered,
  );
});
