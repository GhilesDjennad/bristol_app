import 'package:bristol_app/data/theme_storage.dart';
import 'package:bristol_app/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Un conteneur dont le thème est gardé dans [storage].
ProviderContainer containerWith(ThemeStorage storage) {
  final container = ProviderContainer(
    overrides: [themeStorageProvider.overrideWithValue(storage)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test("suit le téléphone tant que rien n'a été choisi", () {
    final container = containerWith(InMemoryThemeStorage());
    expect(container.read(themeModeProvider), ThemeMode.system);
  });

  test('reprend le thème choisi au lancement précédent', () {
    final container = containerWith(InMemoryThemeStorage(ThemeMode.dark));
    expect(container.read(themeModeProvider), ThemeMode.dark);
  });

  test('sauvegarde le nouveau choix', () {
    final storage = InMemoryThemeStorage();
    final container = containerWith(storage);

    container.read(themeModeProvider.notifier).setMode(ThemeMode.light);

    expect(container.read(themeModeProvider), ThemeMode.light);
    expect(storage.saved, ThemeMode.light);
  });
}
