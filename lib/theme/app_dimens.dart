import 'package:flutter/animation.dart';

/// Espacements : toujours un de ces paliers, jamais une valeur au hasard.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;

  /// Marge gauche et droite de tous les écrans.
  static const screen = 20.0;
}

/// Rayons d'arrondi de l'identité « Électrique ».
abstract final class AppRadius {
  static const sm = 14.0;
  static const md = 20.0; // petites tuiles (statistiques)
  static const lg = 24.0; // tuiles de cours
  static const xl = 28.0; // carte mise en avant
  static const xxl = 32.0; // carte de révision
  static const pill = 999.0; // boutons et pastilles
}

/// Durées et courbes des animations.
abstract final class AppMotion {
  static const press = Duration(milliseconds: 120);
  static const short = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 320);

  static const standard = Curves.easeOutCubic;

  /// Léger dépassement puis retour : le petit « rebond » de la direction B.
  static const bounce = Curves.easeOutBack;
}
