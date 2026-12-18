import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/theme_storage.dart';

/// Où le thème est sauvegardé. Par défaut en mémoire (tests) ; `main()` le
/// remplace par les préférences du téléphone.
final themeStorageProvider = Provider<ThemeStorage>(
  (ref) => InMemoryThemeStorage(),
);

/// Le thème choisi dans les Paramètres : clair, sombre ou celui du
/// téléphone. Le choix est retrouvé au lancement suivant.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(themeStorageProvider).load();

  void setMode(ThemeMode mode) {
    state = mode;
    unawaited(ref.read(themeStorageProvider).save(mode));
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
