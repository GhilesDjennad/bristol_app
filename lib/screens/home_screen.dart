import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/course.dart';
import '../providers/courses_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import '../utils/formatters.dart';
import '../widgets/bristol_button.dart';
import '../widgets/bristol_card.dart';
import '../widgets/bristol_chip.dart';
import '../widgets/bristol_icon_button.dart';
import 'consultation_screen.dart';
import 'import_screen.dart';
import 'review_screen.dart';
import 'settings_screen.dart';

/// Accueil : le cours à réviser en priorité, les chiffres de la semaine,
/// puis tous les cours sous forme de tuiles colorées.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesProvider);
    final courseToReview = ref.watch(courseToReviewProvider);
    final stats = ref.watch(weeklyStatsProvider);

    void open(Widget screen) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    }

    void openImport() => open(const ImportScreen());

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.lg,
                AppSpacing.screen,
                0,
              ),
              sliver: SliverList.list(
                children: [
                  _Header(onOpenSettings: () => open(const SettingsScreen())),
                  const SizedBox(height: AppSpacing.xl),
                  if (courseToReview == null)
                    _EmptyHero(onImport: openImport)
                  else ...[
                    _HeroCard(
                      course: courseToReview,
                      onStart: () => open(ReviewScreen(course: courseToReview)),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _StatsRow(stats: stats),
                    const SizedBox(height: AppSpacing.xxl),
                    _SectionTitle(count: courses.length),
                  ],
                ],
              ),
            ),
            SliverPadding(
              // En bas : assez de place pour que le bouton flottant ne cache
              // pas la dernière rangée de tuiles.
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.md,
                AppSpacing.screen,
                120,
              ),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  // La hauteur suit la taille de texte réglée sur le téléphone.
                  mainAxisExtent: MediaQuery.textScalerOf(context).scale(128),
                ),
                itemCount: courses.length,
                itemBuilder: (context, index) {
                  final course = courses[index];
                  return _CourseTile(
                    course: course,
                    onTap: () => open(ConsultationScreen(courseId: course.id)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: courses.isEmpty
          ? null
          : _ImportButton(onPressed: openImport),
    );
  }
}

/// Score de la dernière session (entre 0 et 1), ou `null` si le cours n'a
/// jamais été révisé.
double? _lastSuccessRate(Course course) {
  if (course.attempts.isEmpty) return null;
  final last = course.attempts.last;
  if (last.results.isEmpty) return null;
  return last.correctCount / last.results.length;
}

class _Header extends StatelessWidget {
  const _Header({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text('Bristol', style: context.text.headlineMedium),
          ),
        ),
        BristolIconButton(
          icon: PhosphorIconsRegular.gearSix,
          tooltip: 'Paramètres',
          onPressed: onOpenSettings,
        ),
      ],
    );
  }
}

/// La grande carte citron : le cours à réviser maintenant.
class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.course, required this.onStart});

  final Course course;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    const ink = BristolPalette.ink;

    final lastReview = course.attempts.isEmpty
        ? null
        : course.attempts.last.date;
    final status = lastReview == null
        ? 'jamais révisé'
        : 'révisé ${formatDaysAgo(lastReview)}';
    final successRate = _lastSuccessRate(course);

    return BristolCard(
      color: BristolPalette.lime,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BristolChip.onFill(label: 'À réviser maintenant'),
          const SizedBox(height: AppSpacing.md),
          Text(
            course.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.headlineLarge?.copyWith(color: ink),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${formatCount(course.flashcards.length, 'fiche')} · $status',
            style: text.bodyMedium?.copyWith(
              color: ink,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              BristolButton(
                label: 'Commencer',
                trailingIcon: PhosphorIconsRegular.arrowRight,
                variant: BristolButtonVariant.ink,
                onPressed: onStart,
              ),
              const Spacer(),
              if (successRate != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatPercent(successRate),
                      style: text.headlineMedium?.copyWith(color: ink),
                    ),
                    Text(
                      'dernier score',
                      style: text.labelSmall?.copyWith(color: ink),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Quand il n'y a encore aucun cours : la carte citron invite à importer.
class _EmptyHero extends StatelessWidget {
  const _EmptyHero({required this.onImport});

  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    const ink = BristolPalette.ink;

    return BristolCard(
      color: BristolPalette.lime,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BristolChip.onFill(label: 'Pour commencer'),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Importez votre premier cours',
            style: text.headlineLarge?.copyWith(color: ink),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Choisissez un PDF : Bristol en tire des flashcards pour réviser.',
            style: text.bodyMedium?.copyWith(color: ink),
          ),
          const SizedBox(height: AppSpacing.lg),
          BristolButton(
            label: 'Importer un PDF',
            icon: PhosphorIconsRegular.plus,
            variant: BristolButtonVariant.ink,
            onPressed: onImport,
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final WeeklyStats stats;

  @override
  Widget build(BuildContext context) {
    final rate = stats.successRate;

    // IntrinsicHeight : les deux tuiles prennent la hauteur de la plus
    // haute, même si l'une a un texte sur deux lignes.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatTile(
              value: '${stats.sessions}',
              label: stats.sessions > 1
                  ? 'sessions cette semaine'
                  : 'session cette semaine',
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _StatTile(
              value: rate == null ? '—' : formatPercent(rate),
              label: 'réussite moyenne',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return BristolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: context.text.headlineMedium),
          const SizedBox(height: 2),
          Text(label, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text('Mes cours', style: context.text.titleLarge),
          ),
        ),
        Text(
          formatCount(count, 'cours', 'cours'),
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}

/// Une tuile colorée de la grille « Mes cours ».
class _CourseTile extends StatelessWidget {
  const _CourseTile({required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  static const _colors = [
    BristolPalette.violet,
    BristolPalette.coral,
    BristolPalette.sky,
  ];

  /// Toujours la même couleur pour un même cours : on la déduit de son id
  /// (la somme des codes de ses caractères), sans rien avoir à stocker.
  Color get _color {
    final sum = course.id.codeUnits.fold<int>(0, (total, unit) => total + unit);
    return _colors[sum % _colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    const ink = BristolPalette.ink;
    final successRate = _lastSuccessRate(course);

    return BristolCard(
      color: _color,
      radius: AppRadius.lg,
      onPressed: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium?.copyWith(color: ink),
          ),
          const SizedBox(height: 2),
          Text(
            formatCount(course.flashcards.length, 'fiche'),
            style: text.labelMedium?.copyWith(color: ink),
          ),
          const Spacer(),
          if (successRate == null)
            const BristolChip.onFill(label: 'Nouveau')
          else
            Text(
              formatPercent(successRate),
              style: text.headlineSmall?.copyWith(color: ink),
            ),
        ],
      ),
    );
  }
}

/// Le bouton flottant « Importer un PDF », avec une ombre pour se détacher
/// des tuiles qui défilent dessous.
class _ImportButton extends StatelessWidget {
  const _ImportButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: BristolButton(
        label: 'Importer un PDF',
        icon: PhosphorIconsRegular.plus,
        variant: BristolButtonVariant.inverse,
        onPressed: onPressed,
      ),
    );
  }
}
