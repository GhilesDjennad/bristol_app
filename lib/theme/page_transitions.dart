import 'package:flutter/material.dart';

/// Transition entre écrans sur Android : le nouvel écran apparaît en fondu
/// en montant légèrement. Plus discrète que le zoom Material par défaut.
class BristolPageTransitionsBuilder extends PageTransitionsBuilder {
  const BristolPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Réglage « Supprimer les animations » du téléphone : changement immédiat.
    if (MediaQuery.disableAnimationsOf(context)) return child;

    // `drive` plutôt qu'un CurvedAnimation : rien à libérer (dispose), et
    // cette méthode est rappelée à chaque reconstruction de la page.
    final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: curved.drive(
          Tween(begin: const Offset(0, 0.04), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}
