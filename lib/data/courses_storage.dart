import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/course.dart';

/// Où les cours sont gardés entre deux lancements de l'app.
///
/// Le reste de l'app ne connaît que cette interface : les tests utilisent
/// une version en mémoire, l'app une version qui écrit dans un fichier.
abstract interface class CoursesStorage {
  Future<List<Course>> load();
  Future<void> save(List<Course> courses);
}

/// Les cours dans un fichier JSON, dans le dossier privé de l'app.
class FileCoursesStorage implements CoursesStorage {
  FileCoursesStorage(this.file);

  /// Le fichier `courses.json` du dossier de données de l'app, invisible
  /// pour l'utilisateur et supprimé avec l'app.
  static Future<FileCoursesStorage> create() async {
    final directory = await getApplicationSupportDirectory();
    return FileCoursesStorage(File('${directory.path}/courses.json'));
  }

  final File file;

  /// À augmenter si la forme du fichier change un jour : on saura alors
  /// quels anciens fichiers convertir.
  static const _formatVersion = 1;

  Future<void> _lastSave = Future.value();

  @override
  Future<List<Course>> load() async {
    if (!await file.exists()) return [];

    try {
      final json = jsonDecode(await file.readAsString());
      return switch (json) {
        {'version': _formatVersion, 'courses': List<dynamic> courses} => [
          for (final course in courses)
            Course.fromJson(course as Map<String, dynamic>),
        ],
        _ => throw const FormatException('Format de fichier inconnu'),
      };
    } catch (error) {
      // Fichier abîmé ou d'un format inconnu : on le met de côté au lieu de
      // l'écraser à la prochaine sauvegarde, puis on repart de zéro.
      debugPrint('Sauvegarde illisible, mise de côté : $error');
      await _setAside();
      return [];
    }
  }

  @override
  Future<void> save(List<Course> courses) {
    // Les sauvegardes s'exécutent l'une après l'autre, jamais en même
    // temps. Une sauvegarde qui échoue n'empêche pas les suivantes.
    final next = _lastSave
        .catchError((Object _) {})
        .then((_) => _write(courses));
    _lastSave = next;
    return next;
  }

  Future<void> _write(List<Course> courses) async {
    final text = jsonEncode({
      'version': _formatVersion,
      'courses': [for (final course in courses) course.toJson()],
    });
    // On écrit d'abord un fichier temporaire, puis on le renomme : si l'app
    // est fermée en pleine écriture, l'ancien fichier reste intact.
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(text, flush: true);
    await temp.rename(file.path);
  }

  Future<void> _setAside() async {
    try {
      await file.rename('${file.path}.corrupt');
    } on FileSystemException {
      // Impossible de le déplacer : il sera simplement remplacé.
    }
  }
}

/// Les cours en mémoire seulement : rien n'est écrit sur le disque, et tout
/// disparaît à la fermeture de l'app. Sert dans les tests.
class InMemoryCoursesStorage implements CoursesStorage {
  InMemoryCoursesStorage([this.saved = const []]);

  /// La dernière liste sauvegardée.
  List<Course> saved;

  @override
  Future<List<Course>> load() async => saved;

  @override
  Future<void> save(List<Course> courses) async {
    saved = courses;
  }
}
