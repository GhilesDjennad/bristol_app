import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../dev/demo_courses.dart';
import '../providers/courses_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import '../widgets/bristol_button.dart';
import '../widgets/bristol_card.dart';
import '../widgets/bristol_chip.dart';
import '../widgets/bristol_icon_button.dart';
import '../widgets/bristol_progress_bar.dart';
import '../widgets/bristol_segmented_control.dart';
import '../widgets/confirm_sheet.dart';
import 'loading_screen.dart';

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
            const SizedBox(height: AppSpacing.xl),
            const _ThemeModeSwitcher(),
            const SizedBox(height: AppSpacing.md),
            const _DemoDataButton(),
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
              title: 'Écrans de test',
              children: [
                BristolButton(
                  label: 'Génération réussie',
                  icon: PhosphorIconsRegular.sparkle,
                  variant: BristolButtonVariant.neutral,
                  expand: true,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoadingScreen(
                        courseName: 'Cours de test',
                        cardCount: 10,
                      ),
                    ),
                  ),
                ),
                BristolButton(
                  label: 'Génération en échec',
                  icon: PhosphorIconsRegular.warningCircle,
                  variant: BristolButtonVariant.neutral,
                  expand: true,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoadingScreen(
                        courseName: 'Cours de test',
                        cardCount: 10,
                        simulateFailure: true,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const _Section(
              title: 'Progression et sélecteur',
              children: [_ProgressDemo()],
            ),
            _Section(
              title: 'Confirmation',
              children: [
                BristolButton(
                  label: 'Supprimer ce cours',
                  icon: PhosphorIconsRegular.trash,
                  variant: BristolButtonVariant.neutral,
                  expand: true,
                  onPressed: () async {
                    final confirmed = await showConfirmSheet(
                      context,
                      title: 'Supprimer ce cours ?',
                      message: '« Photosynthèse » et tout son historique seront définitivement supprimés.',
                      confirmLabel: 'Supprimer',
                      destructive: true,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          confirmed ? 'Supprimé (pour de faux)' : 'Annulé',
                        ),
                      ),
                    );
                  },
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

/// Bascule clair / sombre / système directement dans la galerie.
/// Elle lit et modifie le même provider que l'écran Paramètres.
class _ThemeModeSwitcher extends ConsumerWidget {
  const _ThemeModeSwitcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);

    return BristolSegmentedControl<ThemeMode>(
      selected: mode,
      onChanged: (value) => ref.read(themeModeProvider.notifier).setMode(value),
      segments: [
        BristolSegment(
          value: ThemeMode.light,
          label: 'Clair',
          icon: PhosphorIconsRegular.sun,
        ),
        BristolSegment(
          value: ThemeMode.dark,
          label: 'Sombre',
          icon: PhosphorIconsRegular.moon,
        ),
        BristolSegment(
          value: ThemeMode.system,
          label: 'Système',
          icon: PhosphorIconsRegular.circleHalf,
        ),
      ],
    );
  }
}

/// Démo : le sélecteur pilote la barre, pour voir son animation.
class _ProgressDemo extends StatefulWidget {
  const _ProgressDemo();

  @override
  State<_ProgressDemo> createState() => _ProgressDemoState();
}

class _ProgressDemoState extends State<_ProgressDemo> {
  double _progress = 0.29;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BristolProgressBar(value: _progress, semanticLabel: 'Progression'),
        const SizedBox(height: AppSpacing.lg),
        BristolSegmentedControl<double>(
          selected: _progress,
          onChanged: (value) => setState(() => _progress = value),
          segments: const [
            BristolSegment(value: 0.29, label: '7 / 24'),
            BristolSegment(value: 0.5, label: '12 / 24'),
            BristolSegment(value: 1.0, label: '24 / 24'),
          ],
        ),
      ],
    );
  }
}

/// Ajoute 4 cours fictifs, avec un historique, pour tester les écrans.
class _DemoDataButton extends ConsumerWidget {
  const _DemoDataButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BristolButton(
      label: 'Ajouter des cours de démo',
      icon: PhosphorIconsRegular.plus,
      variant: BristolButtonVariant.neutral,
      expand: true,
      onPressed: () {
        final notifier = ref.read(coursesProvider.notifier);
        for (final course in buildDemoCourses()) {
          notifier.add(course);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('4 cours de démo ajoutés')),
        );
      },
    );
  }
}
