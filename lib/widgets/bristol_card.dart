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
    this.heroTag,
  });

  final Widget child;

  /// Par défaut : la couleur des surfaces.
  final Color? color;

  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onPressed;

  /// Si renseigné, le fond de la carte « vole » vers la carte qui porte le
  /// même tag sur l'écran suivant (transition Hero). Seul le fond voyage :
  /// le contenu change de mise en page d'un écran à l'autre.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: color ?? context.colors.surface,
      borderRadius: BorderRadius.circular(radius),
    );
    final heroTag = this.heroTag;

    final Widget card = heroTag == null
        ? Container(padding: padding, decoration: decoration, child: child)
        : Stack(
            // Le contenu reçoit les mêmes contraintes qu'avant : la carte
            // garde exactement la même taille qu'avec un Container.
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(
                child: HeroMode(
                  // « Supprimer les animations » : pas de vol non plus.
                  enabled: !MediaQuery.disableAnimationsOf(context),
                  child: Hero(
                    tag: heroTag,
                    child: DecoratedBox(decoration: decoration),
                  ),
                ),
              ),
              Padding(padding: padding, child: child),
            ],
          );

    if (onPressed == null) return card;
    return PressableScale(onPressed: onPressed, scale: 0.98, child: card);
  }
}
