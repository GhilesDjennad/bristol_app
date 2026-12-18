import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Où le thème choisi est gardé entre deux lancements de l'app.
abstract interface class ThemeStorage {
  /// Immédiat : le thème doit être connu avant le premier écran.
  ThemeMode load();
  Future<void> save(ThemeMode mode);
}

/// Le thème dans les préférences du téléphone (`shared_preferences`).
class PreferencesThemeStorage implements ThemeStorage {
  PreferencesThemeStorage(this._preferences);

  /// Charge les préférences une fois au démarrage : les lectures suivantes
  /// se font ensuite en mémoire, sans attendre.
  static Future<PreferencesThemeStorage> create() async {
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: {_key}),
    );
    return PreferencesThemeStorage(preferences);
  }

  static const _key = 'theme_mode';

  final SharedPreferencesWithCache _preferences;

  @override
  ThemeMode load() {
    // On enregistre le nom (« dark ») plutôt que la position dans l'enum :
    // le nom reste valable même si l'ordre des valeurs change un jour.
    final name = _preferences.getString(_key);
    return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  @override
  Future<void> save(ThemeMode mode) => _preferences.setString(_key, mode.name);
}

/// Le thème en mémoire seulement : rien n'est écrit, tout est oublié à la
/// fermeture de l'app. Sert dans les tests.
class InMemoryThemeStorage implements ThemeStorage {
  InMemoryThemeStorage([this.saved = ThemeMode.system]);

  /// Le dernier thème sauvegardé.
  ThemeMode saved;

  @override
  ThemeMode load() => saved;

  @override
  Future<void> save(ThemeMode mode) async {
    saved = mode;
  }
}
