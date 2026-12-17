import 'package:flutter/material.dart';

/// Palette brute de l'identité « Électrique ».
///
/// Les écrans ne lisent pas ces constantes directement : ils passent par
/// [BristolColors], qui donne la bonne valeur selon le mode clair ou sombre.
abstract final class BristolPalette {
  // Couleurs de marque, identiques en clair et en sombre.
  static const lime = Color(0xFFC6F13D);
  static const violet = Color(0xFF8F7DFF);
  static const coral = Color(0xFFFF6B57);
  static const sky = Color(0xFF5CC8FF);

  /// Texte posé sur une couleur de marque (citron, violet, corail, ciel).
  static const ink = Color(0xFF0E0F13);

  // Mode sombre.
  static const darkBackground = Color(0xFF0E0F13);
  static const darkSurface = Color(0xFF191B22);
  static const darkSurfaceMuted = Color(0xFF262933);
  static const darkBorder = Color(0xFF2C2F39);
  static const darkTextPrimary = Color(0xFFF4F4F6);
  static const darkTextSecondary = Color(0xFFA0A3AF);

  // Mode clair.
  static const lightBackground = Color(0xFFF2F1EC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceMuted = Color(0xFFE4E3DC);
  static const lightBorder = Color(0xFFDEDDD6);
  static const lightTextPrimary = Color(0xFF0E0F13);
  static const lightTextSecondary = Color(0xFF565966);
  static const lightSuccessText = Color(0xFF3A6600);
  static const lightDangerText = Color(0xFFB8301A);
}

/// Couleurs « sémantiques » de Bristol : chaque nom dit à quoi sert la
/// couleur, pas à quoi elle ressemble. Une instance pour le clair, une pour
/// le sombre ; Flutter choisit la bonne selon le mode actif.
@immutable
class BristolColors extends ThemeExtension<BristolColors> {
  const BristolColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.danger,
    required this.onFill,
    required this.successText,
    required this.dangerText,
  });

  /// Fond des écrans.
  final Color background;

  /// Cartes, champs de saisie, feuilles du bas.
  final Color surface;

  /// Surface en retrait : pistes de progression, tuiles neutres.
  final Color surfaceMuted;

  /// Bordures et séparateurs.
  final Color border;

  final Color textPrimary;
  final Color textSecondary;

  /// Action principale et éléments mis en avant :
  /// citron en sombre, encre en clair.
  final Color accent;

  /// Texte et icônes posés sur [accent].
  final Color onAccent;

  /// Remplissage du bouton « Je savais » (citron).
  final Color success;

  /// Remplissage du bouton « À revoir » (corail).
  final Color danger;

  /// Texte posé sur un remplissage de marque (citron, violet, corail, ciel).
  final Color onFill;

  /// Texte ou icône « réussi », posé directement sur le fond.
  final Color successText;

  /// Texte ou icône « raté » ou « supprimer », posé directement sur le fond.
  final Color dangerText;

  static const dark = BristolColors(
    background: BristolPalette.darkBackground,
    surface: BristolPalette.darkSurface,
    surfaceMuted: BristolPalette.darkSurfaceMuted,
    border: BristolPalette.darkBorder,
    textPrimary: BristolPalette.darkTextPrimary,
    textSecondary: BristolPalette.darkTextSecondary,
    accent: BristolPalette.lime,
    onAccent: BristolPalette.ink,
    success: BristolPalette.lime,
    danger: BristolPalette.coral,
    onFill: BristolPalette.ink,
    successText: BristolPalette.lime,
    dangerText: BristolPalette.coral,
  );

  static const light = BristolColors(
    background: BristolPalette.lightBackground,
    surface: BristolPalette.lightSurface,
    surfaceMuted: BristolPalette.lightSurfaceMuted,
    border: BristolPalette.lightBorder,
    textPrimary: BristolPalette.lightTextPrimary,
    textSecondary: BristolPalette.lightTextSecondary,
    accent: BristolPalette.ink,
    onAccent: BristolPalette.lime,
    success: BristolPalette.lime,
    danger: BristolPalette.coral,
    onFill: BristolPalette.ink,
    successText: BristolPalette.lightSuccessText,
    dangerText: BristolPalette.lightDangerText,
  );

  @override
  BristolColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? onAccent,
    Color? success,
    Color? danger,
    Color? onFill,
    Color? successText,
    Color? dangerText,
  }) {
    return BristolColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      onFill: onFill ?? this.onFill,
      successText: successText ?? this.successText,
      dangerText: dangerText ?? this.dangerText,
    );
  }

  /// Utilisé par Flutter pour animer le passage clair <-> sombre.
  @override
  BristolColors lerp(ThemeExtension<BristolColors>? other, double t) {
    if (other is! BristolColors) return this;
    return BristolColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onFill: Color.lerp(onFill, other.onFill, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      dangerText: Color.lerp(dangerText, other.dangerText, t)!,
    );
  }
}

/// Anciens noms de couleurs, gardés uniquement pour que les écrans actuels
/// compilent pendant la refonte. On supprimera cette classe quand tous les
/// écrans utiliseront [BristolColors].
abstract final class AppColors {
  static const backgroundLight = BristolPalette.lightBackground;
  static const backgroundDark = BristolPalette.darkBackground;
  static const surfaceLight = BristolPalette.lightSurface;
  static const surfaceDark = BristolPalette.darkSurface;
  static const textPrimaryLight = BristolPalette.lightTextPrimary;
  static const textPrimaryDark = BristolPalette.darkTextPrimary;
  static const textSecondaryLight = BristolPalette.lightTextSecondary;
  static const textSecondaryDark = BristolPalette.darkTextSecondary;
  static const accentLight = BristolPalette.ink;
  static const accentDark = BristolPalette.lime;
  static const borderLight = BristolPalette.lightBorder;
  static const borderDark = BristolPalette.darkBorder;
  static const ratingEasyLight = BristolPalette.lightSuccessText;
  static const ratingEasyDark = BristolPalette.lime;
  static const ratingHardLight = BristolPalette.lightDangerText;
  static const ratingHardDark = BristolPalette.coral;
}
