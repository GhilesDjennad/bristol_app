import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../providers/courses_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import '../utils/formatters.dart';
import '../widgets/bristol_card.dart';
import '../widgets/bristol_icon_button.dart';
import '../widgets/confirm_sheet.dart';
import '../widgets/theme_mode_selector.dart';
import '../widgets/section_title.dart';
import 'component_gallery_screen.dart';

/// Version affichée dans « À propos ». À garder en phase avec `version`
/// dans pubspec.yaml.
const _appVersion = '1.0.0';

/// Paramètres : thème, données, et quelques mots sur l'app.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmSheet(
      context,
      title: 'Tout réinitialiser ?',
      message:
          'Tous vos cours et leur historique seront définitivement supprimés.',
      confirmLabel: 'Tout supprimer',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    ref.read(coursesProvider.notifier).reset();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Toutes les données ont été supprimées')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesProvider);
    final cardCount = courses.fold<int>(
      0,
      (sum, course) => sum + course.flashcards.length,
    );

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
                  icon: PhosphorIconsRegular.arrowLeft,
                  tooltip: 'Retour',
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Paramètres',
                      style: context.text.headlineMedium,
                    ),
                  ),
                ),
              ],
            ),
            const SectionTitle('Apparence'),
            const ThemeModeSelector(),
            const SectionTitle('Données'),
            _SettingsTile(
              icon: PhosphorIconsRegular.cardsThree,
              title: formatCount(courses.length, 'cours', 'cours'),
              subtitle: '${formatCount(cardCount, 'fiche')} au total',
            ),
            const SizedBox(height: AppSpacing.sm),
            _SettingsTile(
              icon: PhosphorIconsRegular.trash,
              title: 'Réinitialiser les données',
              subtitle: 'Supprime tous les cours et leur historique',
              destructive: true,
              // Grisé quand il n'y a rien à supprimer.
              enabled: courses.isNotEmpty,
              onTap: () => _confirmReset(context, ref),
            ),
            // Visible seulement pendant le développement (flutter run).
            if (kDebugMode) ...[
              const SectionTitle('Développement'),
              _SettingsTile(
                icon: PhosphorIconsRegular.sparkle,
                title: 'Galerie des composants',
                subtitle: 'Composants, données de démo, écrans de test',
                showChevron: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ComponentGalleryScreen(),
                  ),
                ),
              ),
            ],
            const SectionTitle('À propos'),
            const _AboutCard(),
            const SizedBox(height: AppSpacing.sm),
            _SettingsTile(
              icon: PhosphorIconsRegular.fileText,
              title: 'Licences',
              subtitle: 'Polices et bibliothèques open source',
              showChevron: true,
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Bristol',
                applicationVersion: _appVersion,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Une ligne de réglage : icône ronde, titre, sous-titre, et une flèche
/// quand elle mène à un autre écran.
class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
    this.showChevron = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// `null` = simple ligne d'information, pas appuyable.
  final VoidCallback? onTap;

  final bool enabled;

  /// En rouge : une action qui supprime quelque chose.
  final bool destructive;

  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final accent = destructive ? c.dangerText : c.textPrimary;
    final subtitle = this.subtitle;

    return BristolCard(
      onPressed: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: accent),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall?.copyWith(color: accent)),
                  if (subtitle != null) Text(subtitle, style: text.bodySmall),
                ],
              ),
            ),
            if (showChevron)
              Icon(
                PhosphorIconsRegular.caretRight,
                size: 18,
                color: c.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    final text = context.text;

    return BristolCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          // En attendant le nouveau logo : un « B » sur une carte citron.
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: BristolPalette.lime,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              'B',
              style: text.headlineMedium?.copyWith(color: BristolPalette.ink),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bristol', style: text.titleLarge),
                Text('Vos cours en flashcards', style: text.bodySmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Version $_appVersion',
                  style: text.labelSmall?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
