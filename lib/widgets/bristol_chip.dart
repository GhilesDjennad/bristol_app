import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/theme_context.dart';

/// Petite pastille de texte : « Nouveau », « À réviser maintenant », un score…
class BristolChip extends StatelessWidget {
  const BristolChip({
    super.key,
    required this.label,
    this.background,
    this.foreground,
  });

  /// Version pour une pastille posée sur une couleur de marque
  /// (carte citron, tuile violette…) : fond d'encre à 10 %, texte encre.
  const BristolChip.onFill({super.key, required this.label})
    : background = _inkTint,
      foreground = BristolPalette.ink;

  static const _inkTint = Color(0x1A0E0F13); // encre à 10 % d'opacité

  final String label;

  /// Par défaut : la couleur des surfaces.
  final Color? background;

  /// Par défaut : la couleur du texte.
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: ShapeDecoration(
        color: background ?? c.surface,
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: context.text.labelMedium!.copyWith(
          color: foreground ?? c.textPrimary,
        ),
      ),
    );
  }
}
