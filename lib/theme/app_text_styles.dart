import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typographie de Bristol : Bricolage Grotesque pour les titres et les
/// chiffres, DM Sans pour le texte et les boutons.
abstract final class BristolTypography {
  static const _display = 'Bricolage Grotesque';
  static const _body = 'DM Sans';

  static TextStyle _heading(double size, {double height = 1.1}) {
    return GoogleFonts.getFont(
      _display,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: height,
      letterSpacing: -0.02 * size,
    );
  }

  static TextStyle _text(
    double size,
    FontWeight weight, {
    double height = 1.45,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.getFont(
      _body,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Échelle complète : chaque rôle du TextTheme est défini, pour qu'aucun
  /// widget Material (barre du haut, champ, boîte de dialogue) ne retombe
  /// sur la police par défaut.
  static TextTheme textTheme(BristolColors c) {
    final theme = TextTheme(
      displayLarge: _heading(56, height: 1.0), // gros score « 15 / 24 »
      displayMedium: _heading(44, height: 1.0),
      displaySmall: _heading(36, height: 1.05),
      headlineLarge: _heading(32, height: 1.05), // cours mis en avant
      headlineMedium: _heading(28), // titres d'écran, chiffres des stats
      headlineSmall: _heading(24, height: 1.2), // réponse sur la carte
      titleLarge: _heading(20, height: 1.2), // titres de section
      titleMedium: _heading(18, height: 1.15), // nom d'un cours dans une tuile
      titleSmall: _text(15, FontWeight.w700),
      bodyLarge: _text(16, FontWeight.w400), // champs de saisie, texte long
      bodyMedium: _text(15, FontWeight.w400),
      bodySmall: _text(13, FontWeight.w500), // informations secondaires
      labelLarge: _text(15, FontWeight.w700, height: 1.2), // boutons
      labelMedium: _text(13, FontWeight.w700, height: 1.2), // pastilles
      labelSmall: _text(12, FontWeight.w700, height: 1.2, letterSpacing: 0.4),
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    return theme.copyWith(
      bodySmall: theme.bodySmall?.copyWith(color: c.textSecondary),
    );
  }
}

/// Anciens styles, gardés uniquement pour que les écrans actuels compilent
/// pendant la refonte. On supprimera cette classe quand tous les écrans
/// utiliseront le TextTheme.
abstract final class AppTextStyles {
  static TextStyle flashcardFront(Color color) =>
      BristolTypography._heading(26, height: 1.2).copyWith(color: color);

  static TextStyle screenTitle(Color color) =>
      BristolTypography._heading(24).copyWith(color: color);

  static TextStyle sectionTitle(Color color) =>
      BristolTypography._heading(18, height: 1.15).copyWith(color: color);

  static TextStyle body(Color color) =>
      BristolTypography._text(15, FontWeight.w400).copyWith(color: color);

  static TextStyle caption(Color color) =>
      BristolTypography._text(13, FontWeight.w500).copyWith(color: color);

  static TextStyle buttonLabel(Color color) => BristolTypography._text(
    15,
    FontWeight.w700,
    height: 1.2,
  ).copyWith(color: color);
}
