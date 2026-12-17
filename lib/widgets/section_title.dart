import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';

/// Titre de section, annoncé comme un titre au lecteur d'écran, avec une
/// petite info facultative à droite (par exemple « 4 cours »).
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.label, {
    super.key,
    this.trailing,
    this.padding = const EdgeInsets.only(
      top: AppSpacing.xxl,
      bottom: AppSpacing.md,
    ),
  });

  final String label;
  final String? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(label, style: context.text.titleLarge),
            ),
          ),
          if (trailing != null) Text(trailing, style: context.text.bodySmall),
        ],
      ),
    );
  }
}
