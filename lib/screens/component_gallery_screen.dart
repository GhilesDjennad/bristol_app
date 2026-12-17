import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import '../widgets/bristol_button.dart';
import '../widgets/bristol_card.dart';
import '../widgets/bristol_chip.dart';
import '../widgets/bristol_icon_button.dart';

/// Écran de développement : montre tous les composants communs, pour les
/// vérifier en clair et en sombre. Accessible depuis Paramètres, en debug
/// uniquement.
class ComponentGalleryScreen extends StatelessWidget {
  const ComponentGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    void noop() {}

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.lg,
            AppSpacing.screen,
            AppSpacing.xxxl,
          ),
          children: [
            Row(
              children: [
                BristolIconButton(
                  icon: PhosphorIconsRegular.x,
                  tooltip: 'Fermer',
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: AppSpacing.md),
                Text('Composants', style: text.headlineMedium),
              ],
            ),
            _Section(
              title: 'Boutons',
              children: [
                BristolButton(
                  label: 'Commencer',
                  icon: PhosphorIconsRegular.sparkle,
                  expand: true,
                  onPressed: noop,
                ),
                BristolButton(
                  label: 'Paramètres',
                  icon: PhosphorIconsRegular.gearSix,
                  variant: BristolButtonVariant.neutral,
                  expand: true,
                  onPressed: noop,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: BristolButton(
                    label: 'Importer un PDF',
                    icon: PhosphorIconsRegular.plus,
                    variant: BristolButtonVariant.inverse,
                    onPressed: noop,
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: BristolButton(
                        label: 'À revoir',
                        icon: PhosphorIconsRegular.x,
                        variant: BristolButtonVariant.danger,
                        size: BristolButtonSize.large,
                        expand: true,
                        onPressed: noop,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: BristolButton(
                        label: 'Je savais',
                        icon: PhosphorIconsRegular.check,
                        variant: BristolButtonVariant.success,
                        size: BristolButtonSize.large,
                        expand: true,
                        onPressed: noop,
                      ),
                    ),
                  ],
                ),
                const BristolButton(
                  label: 'Désactivé',
                  expand: true,
                  onPressed: null,
                ),
              ],
            ),
            _Section(
              title: 'Boutons ronds',
              children: [
                Row(
                  children: [
                    BristolIconButton(
                      icon: PhosphorIconsRegular.gearSix,
                      tooltip: 'Paramètres',
                      onPressed: noop,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    BristolIconButton(
                      icon: PhosphorIconsRegular.x,
                      tooltip: 'Fermer',
                      onPressed: noop,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    BristolIconButton(
                      icon: PhosphorIconsRegular.trash,
                      tooltip: 'Supprimer',
                      foreground: c.dangerText,
                      onPressed: noop,
                    ),
                  ],
                ),
              ],
            ),
            _Section(
              title: 'Pastilles',
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    const BristolChip(label: 'Photosynthèse'),
                    BristolChip(label: 'Nouveau', background: c.surfaceMuted),
                    const BristolChip(
                      label: '83 %',
                      background: BristolPalette.violet,
                      foreground: BristolPalette.ink,
                    ),
                  ],
                ),
              ],
            ),
            _Section(
              title: 'Cartes',
              children: [
                BristolCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('3', style: text.headlineMedium),
                      Text('sessions cette semaine', style: text.bodySmall),
                    ],
                  ),
                ),
                BristolCard(
                  color: BristolPalette.lime,
                  radius: AppRadius.xl,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  onPressed: noop,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BristolChip.onFill(label: 'À réviser maintenant'),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Photosynthèse',
                        style: text.headlineLarge?.copyWith(
                          color: BristolPalette.ink,
                        ),
                      ),
                      Text(
                        '24 fiches · appuyez pour tester',
                        style: text.bodyMedium?.copyWith(
                          color: BristolPalette.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Un titre de section suivi de ses exemples, espacés régulièrement.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: context.text.titleLarge),
          const SizedBox(height: AppSpacing.md),
          for (final child in children) ...[
            child,
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
