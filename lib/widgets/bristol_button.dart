import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import 'pressable_scale.dart';

enum BristolButtonVariant {
  /// Action principale : citron en sombre, noir en clair.
  primary,

  /// « Je savais » : citron dans les deux modes.
  success,

  /// « À revoir » : corail dans les deux modes.
  danger,

  /// Action secondaire, sur une surface.
  neutral,

  /// Inverse du fond : blanc en sombre, noir en clair (« Importer un PDF »).
  inverse,

  /// Encre et citron dans les deux modes : pour un bouton posé sur une
  /// couleur de marque, comme « Commencer » sur la carte citron.
  ink,
}

enum BristolButtonSize { regular, large }

/// Le bouton en pilule de Bristol. Un seul composant pour toute l'app :
/// on choisit sa couleur avec [variant] au lieu de recopier un style.
class BristolButton extends StatelessWidget {
  const BristolButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = BristolButtonVariant.primary,
    this.size = BristolButtonSize.regular,
    this.expand = false,
  });

  final String label;

  /// `null` = bouton désactivé.
  final VoidCallback? onPressed;

  /// Icône avant le texte.
  final IconData? icon;

  /// Icône après le texte (par exemple une flèche).
  final IconData? trailingIcon;

  final BristolButtonVariant variant;
  final BristolButtonSize size;

  /// `true` = prend toute la largeur disponible.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final (background, foreground) = switch (variant) {
      BristolButtonVariant.primary => (c.accent, c.onAccent),
      BristolButtonVariant.success => (c.success, c.onFill),
      BristolButtonVariant.danger => (c.danger, c.onFill),
      BristolButtonVariant.neutral => (c.surface, c.textPrimary),
      BristolButtonVariant.inverse => (c.textPrimary, c.background),
      BristolButtonVariant.ink => (BristolPalette.ink, BristolPalette.lime),
    };

    final isLarge = size == BristolButtonSize.large;
    final textStyle = context.text.labelLarge!.copyWith(
      color: foreground,
      fontSize: isLarge ? 16 : 15,
    );

    return PressableScale(
      onPressed: onPressed,
      child: Container(
        height: isLarge ? 64 : 56,
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        decoration: ShapeDecoration(
          color: background,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: foreground),
              const SizedBox(width: AppSpacing.sm),
            ],
            Text(
              label,
              style: textStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Icon(trailingIcon, size: 20, color: foreground),
            ],
          ],
        ),
      ),
    );
  }
}
