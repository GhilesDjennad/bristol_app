import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';

/// Barre de progression en pilule. Quand [value] change, le remplissage
/// glisse jusqu'à sa nouvelle position au lieu de sauter.
class BristolProgressBar extends StatelessWidget {
  const BristolProgressBar({
    super.key,
    required this.value,
    this.height = 10,
    this.color,
    this.trackColor,
    this.semanticLabel,
  });

  /// Entre 0 (vide) et 1 (pleine).
  final double value;

  final double height;

  /// Par défaut : la couleur d'accent (citron en sombre, encre en clair).
  final Color? color;

  /// Par défaut : la surface en retrait.
  final Color? trackColor;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final progress = value.clamp(0.0, 1.0).toDouble();

    return Semantics(
      label: semanticLabel,
      value: '${(progress * 100).round()} %',
      child: Container(
        height: height,
        alignment: Alignment.centerLeft,
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: trackColor ?? c.surfaceMuted,
          shape: const StadiumBorder(),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: progress),
          duration: AppMotion.medium,
          curve: AppMotion.standard,
          builder: (context, animatedValue, _) => FractionallySizedBox(
            widthFactor: animatedValue,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: color ?? c.accent,
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
