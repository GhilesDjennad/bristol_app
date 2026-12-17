import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import 'pressable_scale.dart';

/// Bloc arrondi de base : tuiles de statistiques, carte mise en avant,
/// lignes des paramètres. Devient appuyable si on lui donne [onPressed].
class BristolCard extends StatelessWidget {
  const BristolCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppRadius.md,
    this.onPressed,
  });

  final Widget child;

  /// Par défaut : la couleur des surfaces.
  final Color? color;

  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.colors.surface,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );

    if (onPressed == null) return card;
    return PressableScale(onPressed: onPressed, scale: 0.98, child: card);
  }
}
