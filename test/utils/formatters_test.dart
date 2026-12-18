import 'package:bristol_app/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

/// Espace insécable, utilisé avant « % », « Ko », « Mo » et dans les dates.
const nbsp = '\u00A0';

void main() {
  group('formatCount', () {
    test('garde 0 et 1 au singulier, comme en français', () {
      expect(formatCount(0, 'fiche'), '0 fiche');
      expect(formatCount(1, 'fiche'), '1 fiche');
      expect(formatCount(24, 'fiche'), '24 fiches');
    });

    test('utilise le pluriel donné pour les mots irréguliers', () {
      expect(formatCount(3, 'cours', 'cours'), '3 cours');
    });
  });

  test('formatPercent arrondit et ajoute une espace insécable', () {
    expect(formatPercent(0.62), '62$nbsp%');
    expect(formatPercent(2 / 3), '67$nbsp%');
    expect(formatPercent(1), '100$nbsp%');
  });

  test('formatFileSize passe des Ko aux Mo avec une virgule', () {
    expect(formatFileSize(356000), '348${nbsp}Ko');
    expect(formatFileSize(2500000), '2,4${nbsp}Mo');
  });

  test('formatTime écrit les minutes sur deux chiffres', () {
    expect(formatTime(DateTime(2026, 12, 17, 14, 5)), '14h05');
    expect(formatTime(DateTime(2026, 12, 17, 9, 0)), '9h00');
  });

  group('formatDaysAgo', () {
    // Les dates sont construites jour par jour avec le constructeur de
    // DateTime, qui gère lui-même les changements de mois. Retirer
    // `Duration(days: 1)` donnerait parfois un mauvais jour la nuit du
    // passage à l'heure d'été (une journée de 23 heures).
    DateTime daysAgo(int days) {
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day - days, 12);
    }

    test("dit « aujourd'hui » et « hier »", () {
      expect(formatDaysAgo(daysAgo(0)), "aujourd'hui");
      expect(formatDaysAgo(daysAgo(1)), 'hier');
    });

    test('compte les jours au-delà', () {
      expect(formatDaysAgo(daysAgo(5)), 'il y a 5 jours');
    });
  });

  group('formatShortDate', () {
    test("n'affiche pas l'année en cours", () {
      final date = DateTime(DateTime.now().year, 12, 17);
      expect(formatShortDate(date), '17${nbsp}déc.');
    });

    test("affiche l'année si ce n'est pas l'année en cours", () {
      expect(formatShortDate(DateTime(2020, 3, 5)), '5${nbsp}mars 2020');
    });
  });
}
