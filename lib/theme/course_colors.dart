import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Couleurs possibles pour un cours (tuile de l'accueil, carte de la fiche).
const _courseColors = [
  BristolPalette.violet,
  BristolPalette.coral,
  BristolPalette.sky,
];

/// Toujours la même couleur pour un même cours : on la déduit de son id
/// (la somme des codes de ses caractères), sans rien avoir à stocker.
Color courseColor(String courseId) {
  final sum = courseId.codeUnits.fold<int>(0, (total, unit) => total + unit);
  return _courseColors[sum % _courseColors.length];
}

/// Tag Hero du fond coloré d'un cours : il relie la tuile de l'accueil à la
/// grande carte de la fiche, pour que l'une s'agrandisse jusqu'à l'autre.
Object courseHeroTag(String courseId) => 'course-$courseId';
