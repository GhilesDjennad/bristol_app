import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';

/// Champ de texte de Bristol : fond de surface, coins arrondis, sans
/// bordure ; un contour net apparaît quand on tape dedans.
class BristolTextField extends StatelessWidget {
  const BristolTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.maxLength,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String? hintText;

  /// Nombre maximum de caractères (le compteur reste caché).
  final int? maxLength;

  final bool autofocus;
  final ValueChanged<String>? onChanged;

  /// Appelé quand on appuie sur « Terminé » sur le clavier.
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final radius = BorderRadius.circular(AppRadius.md);

    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      maxLength: maxLength,
      autofocus: autofocus,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      style: text.bodyLarge,
      cursorColor: c.textPrimary,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: text.bodyLarge?.copyWith(color: c.textSecondary),
        counterText: '', // on cache le compteur « 0/40 »
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c.textPrimary, width: 2),
        ),
      ),
    );
  }
}
