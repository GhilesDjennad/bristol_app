import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Raccourcis pour lire le thème depuis n'importe quel widget :
/// `context.colors.surface`, `context.text.titleLarge`.
extension BristolThemeContext on BuildContext {
  BristolColors get colors => Theme.of(this).extension<BristolColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
