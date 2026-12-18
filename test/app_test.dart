import 'package:bristol_app/main.dart';
import 'package:bristol_app/models/course.dart';
import 'package:bristol_app/models/flashcard.dart';
import 'package:bristol_app/providers/courses_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets("affiche l'accueil vide au premier lancement", (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    expect(find.text('Bristol'), findsOneWidget);
    expect(find.text('Importez votre premier cours'), findsOneWidget);
  });

  testWidgets("affiche un cours dès qu'il est ajouté", (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    // Le conteneur créé par ProviderScope : on modifie l'état comme le
    // ferait l'écran d'import.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MyApp)),
    );
    container
        .read(coursesProvider.notifier)
        .add(
          const Course(
            id: 'osi',
            name: 'Modèle OSI',
            flashcards: [Flashcard(question: 'Couche 3 ?', answer: 'Réseau')],
          ),
        );
    await tester.pumpAndSettle();

    expect(find.text('Mes cours'), findsOneWidget);
    // Le nom apparaît dans la carte « À réviser » et dans la grille.
    expect(find.text('Modèle OSI'), findsWidgets);
    expect(find.text('Importez votre premier cours'), findsNothing);
  });
}
