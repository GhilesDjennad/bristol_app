import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import 'pressable_scale.dart';

/// Bouton rond de 44 px avec une seule icône (fermer, paramètres…).
/// [tooltip] est obligatoire : c'est ce que lit le lecteur d'écran,
/// puisque le bouton n'a pas de texte.
class BristolIconButton extends StatelessWidget {
  const BristolIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Par défaut : la couleur des surfaces.
  final Color? background;

  /// Par défaut : la couleur du texte.
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return PressableScale(
      onPressed: onPressed,
      scale: 0.9,
      child: Tooltip(
        message: tooltip,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background ?? c.surface,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: foreground ?? c.textPrimary),
        ),
      ),
    );
  }
}
