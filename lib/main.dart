import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/courses_storage.dart';
import 'data/theme_storage.dart';
import 'providers/courses_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Flutter doit être prêt avant d'appeler un plugin (ici path_provider,
  // pour trouver le dossier de l'app), ce qui se fait avant runApp.
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();

  // Lecture des cours sauvegardés. L'écran de démarrage reste affiché
  // pendant ce temps : il n'y a pas d'écran de chargement à prévoir.
  final storage = await FileCoursesStorage.create();
  final courses = await storage.load();
  final themeStorage = await PreferencesThemeStorage.create();

  runApp(
    ProviderScope(
      overrides: [
        coursesStorageProvider.overrideWithValue(storage),
        initialCoursesProvider.overrideWithValue(courses),
        themeStorageProvider.overrideWithValue(themeStorage),
      ],
      child: const MyApp(),
    ),
  );
}

/// Licence (OFL) de chaque police intégrée.
const _fontLicenses = {
  'Bricolage Grotesque': 'assets/licenses/OFL-BricolageGrotesque.txt',
  'DM Sans': 'assets/licenses/OFL-DMSans.txt',
};

/// Les polices sont distribuées avec l'app : leur licence doit l'être aussi.
/// On l'ajoute au registre de Flutter, qu'affiche la page « Licences ».
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: family, value: path) in _fontLicenses.entries) {
      final text = await rootBundle.loadString(path);
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });
}

/// Racine de l'app : elle ne gère plus que le thème. Les cours vivent dans
/// `coursesProvider`, et chaque écran va les chercher lui-même.
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Bristol',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, child) {
        // Icônes de la barre d'état (heure, batterie) claires sur fond
        // sombre, foncées sur fond clair. Les écrans sans AppBar ne le
        // font plus d'eux-mêmes.
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final iconBrightness = isDark ? Brightness.light : Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: iconBrightness,
            statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: Theme.of(context).scaffoldBackgroundColor,
            systemNavigationBarIconBrightness: iconBrightness,
          ),
          child: child!,
        );
      },
      home: const HomeScreen(),
    );
  }
}
