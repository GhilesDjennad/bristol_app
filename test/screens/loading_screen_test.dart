import 'dart:async';

import 'package:bristol_app/data/flashcards_api.dart';
import 'package:bristol_app/models/flashcard.dart';
import 'package:bristol_app/providers/courses_provider.dart';
import 'package:bristol_app/screens/loading_screen.dart';
import 'package:bristol_app/screens/review_screen.dart';
import 'package:bristol_app/theme/app_theme.dart';
import 'package:bristol_app/widgets/bristol_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _cards = [Flashcard(question: 'Couche 3 ?', answer: 'Réseau')];

/// Ouvre l'écran d'attente avec une fausse génération.
Future<void> openLoading(
  WidgetTester tester,
  Future<List<Flashcard>> Function() generate,
) {
  return tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        home: LoadingScreen(
          courseName: 'Réseaux',
          cardCount: 5,
          generate: generate,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('ajoute le cours et ouvre la révision', (tester) async {
    await openLoading(tester, () async => _cards);
    await tester.pumpAndSettle();

    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(find.text('Couche 3 ?'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ReviewScreen)),
    );
    expect(container.read(coursesProvider).single.name, 'Réseaux');
  });

  testWidgets('un PDF refusé : son message, sans « Réessayer »', (
    tester,
  ) async {
    await openLoading(
      tester,
      () async => throw const GenerationException(
        'Ce PDF est protégé.',
        canRetry: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ce PDF est protégé.'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
    expect(find.text("Retour à l'accueil"), findsOneWidget);
  });

  testWidgets('« Réessayer » relance la génération', (tester) async {
    var attempts = 0;
    await openLoading(tester, () async {
      attempts++;
      if (attempts == 1) throw const GenerationException('Pas de réseau.');
      return _cards;
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.byType(ReviewScreen), findsOneWidget);
  });

  testWidgets("la barre n'atteint jamais la fin toute seule", (tester) async {
    // Un serveur qui ne répond jamais.
    await openLoading(tester, () => Completer<List<Flashcard>>().future);
    await tester.pump();
    await tester.pump(const Duration(seconds: 60));

    final bar = tester.widget<BristolProgressBar>(
      find.byType(BristolProgressBar),
    );
    expect(bar.value, closeTo(0.95, 0.001));
  });
}
