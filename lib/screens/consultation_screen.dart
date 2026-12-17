import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/course.dart';
import '../providers/courses_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/course_colors.dart';
import '../theme/theme_context.dart';
import '../utils/formatters.dart';
import '../widgets/bristol_button.dart';
import '../widgets/bristol_card.dart';
import '../widgets/bristol_chip.dart';
import '../widgets/bristol_icon_button.dart';
import '../widgets/bristol_text_field.dart';
import '../widgets/confirm_sheet.dart';
import '../widgets/flashcard_tile.dart';
import 'review_screen.dart';

/// Fiche d'un cours : sa carte de couleur avec le bouton « Réviser », la
/// progression des sessions, puis toutes ses flashcards.
class ConsultationScreen extends ConsumerStatefulWidget {
  final String courseId;

  const ConsultationScreen({super.key, required this.courseId});

  @override
  ConsumerState<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends ConsumerState<ConsultationScreen> {
  /// Dernière version connue du cours. Sert pendant l'animation de sortie
  /// qui suit une suppression, quand le cours n'existe déjà plus.
  Course? _lastKnown;

  Future<void> _rename(Course course) async {
    final newName = await showModalBottomSheet<String>(
      context: context,
      // La feuille peut remonter au-dessus du clavier.
      isScrollControlled: true,
      builder: (context) => _RenameSheet(initialName: course.name),
    );
    if (newName == null || newName.isEmpty || newName == course.name) return;
    ref.read(coursesProvider.notifier).rename(course.id, newName);
  }

  Future<void> _delete(Course course) async {
    final confirmed = await showConfirmSheet(
      context,
      title: 'Supprimer ce cours ?',
      message:
          '« ${course.name} » et tout son historique seront définitivement supprimés.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    // On récupère ce dont on a besoin avant de fermer l'écran.
    final notifier = ref.read(coursesProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);

    Navigator.pop(context);
    notifier.delete(course.id);
    messenger.showSnackBar(
      SnackBar(content: Text('« ${course.name} » supprimé')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final course = ref.watch(courseByIdProvider(widget.courseId)) ?? _lastKnown;
    if (course == null) return const Scaffold();
    _lastKnown = course;

    final cards = course.flashcards;
    final attempts = course.attempts;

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
                const Spacer(),
                BristolIconButton(
                  icon: PhosphorIconsRegular.pencilSimple,
                  tooltip: 'Renommer le cours',
                  onPressed: () => _rename(course),
                ),
                const SizedBox(width: AppSpacing.sm),
                BristolIconButton(
                  icon: PhosphorIconsRegular.trash,
                  tooltip: 'Supprimer le cours',
                  foreground: context.colors.dangerText,
                  onPressed: () => _delete(course),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            _CourseHero(
              course: course,
              onReview: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReviewScreen(course: course),
                ),
              ),
            ),
            if (attempts.isNotEmpty) ...[
              const _SectionTitle('Progression'),
              _ScoreBars(attempts: attempts),
              const SizedBox(height: AppSpacing.md),
              _History(attempts: attempts),
            ],
            _SectionTitle('Les ${formatCount(cards.length, 'fiche')}'),
            for (var i = 0; i < cards.length; i++)
              FlashcardTile(card: cards[i], number: i + 1),
          ],
        ),
      ),
    );
  }
}

/// Score d'une session, entre 0 et 1.
double _successRate(Attempt attempt) =>
    attempt.results.isEmpty ? 0 : attempt.correctCount / attempt.results.length;

/// La carte de couleur du cours : nom, chiffres et bouton « Réviser ».
class _CourseHero extends StatelessWidget {
  const _CourseHero({required this.course, required this.onReview});

  final Course course;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    const ink = BristolPalette.ink;
    final attempts = course.attempts;

    final status = attempts.isEmpty
        ? 'Jamais révisé'
        : 'Révisé ${formatDaysAgo(attempts.last.date)}';
    final best = attempts.isEmpty
        ? null
        : attempts.map(_successRate).reduce((a, b) => a > b ? a : b);

    return BristolCard(
      color: courseColor(course.id),
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BristolChip.onFill(
            label: formatCount(course.flashcards.length, 'fiche'),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(
              course.name,
              style: text.headlineLarge?.copyWith(color: ink),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            status,
            style: text.bodyMedium?.copyWith(
              color: ink,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (best != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _HeroStat(
                    value: '${attempts.length}',
                    label: attempts.length > 1 ? 'sessions' : 'session',
                  ),
                ),
                Expanded(
                  child: _HeroStat(
                    value: formatPercent(best),
                    label: 'meilleur score',
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          BristolButton(
            label: 'Réviser',
            trailingIcon: PhosphorIconsRegular.arrowRight,
            variant: BristolButtonVariant.ink,
            expand: true,
            onPressed: onReview,
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    const ink = BristolPalette.ink;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: context.text.headlineMedium?.copyWith(color: ink)),
        Text(label, style: context.text.labelMedium?.copyWith(color: ink)),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxl,
        bottom: AppSpacing.md,
      ),
      child: Semantics(
        header: true,
        child: Text(label, style: context.text.titleLarge),
      ),
    );
  }
}

/// Un petit graphique : une barre par session (les 8 dernières), de la
/// plus ancienne à gauche à la plus récente à droite.
class _ScoreBars extends StatelessWidget {
  const _ScoreBars({required this.attempts});

  final List<Attempt> attempts;

  static const _maxBars = 8;
  static const _chartHeight = 96.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final recent = attempts.length > _maxBars
        ? attempts.sublist(attempts.length - _maxBars)
        : attempts;
    final rates = recent.map(_successRate).toList();

    // Pour le lecteur d'écran, le graphique devient une phrase.
    final description =
        'Scores des dernières sessions : '
        '${rates.map(formatPercent).join(', ')}';

    return BristolCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Semantics(
        label: description,
        child: ExcludeSemantics(
          child: SizedBox(
            height: _chartHeight + 24,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < rates.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Le pourcentage s'affiche au-dessus de la dernière barre.
                        if (i == rates.length - 1)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              formatPercent(rates[i]),
                              style: context.text.labelSmall,
                            ),
                          ),
                        Container(
                          // Une barre minimale reste visible même à 0 %.
                          height: (rates[i] * _chartHeight)
                              .clamp(6.0, _chartHeight)
                              .toDouble(),
                          decoration: BoxDecoration(
                            color: c.accent,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Les barres restent fines quand il y a peu de sessions.
                for (var i = rates.length; i < _maxBars; i++) ...[
                  const SizedBox(width: AppSpacing.sm),
                  const Expanded(child: SizedBox()),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// La liste des sessions, la plus récente en haut.
class _History extends StatelessWidget {
  const _History({required this.attempts});

  final List<Attempt> attempts;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final newestFirst = attempts.reversed.toList();

    return BristolCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: [
          for (var i = 0; i < newestFirst.length; i++) ...[
            if (i > 0) Divider(height: 1, color: c.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatShortDate(newestFirst[i].date),
                          style: text.titleSmall,
                        ),
                        Text(
                          formatTime(newestFirst[i].date),
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  BristolChip(
                    label:
                        '${newestFirst[i].correctCount}/'
                        '${newestFirst[i].results.length} · '
                        '${formatPercent(_successRate(newestFirst[i]))}',
                    background: c.surfaceMuted,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Feuille du bas pour renommer le cours. Renvoie le nouveau nom, ou
/// `null` si on annule.
class _RenameSheet extends StatefulWidget {
  const _RenameSheet({required this.initialName});

  final String initialName;

  @override
  State<_RenameSheet> createState() => _RenameSheetState();
}

class _RenameSheetState extends State<_RenameSheet> {
  late final _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Laisse la place au clavier sous la feuille.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xxl,
            0,
            AppSpacing.xxl,
            AppSpacing.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Renommer le cours', style: context.text.headlineSmall),
              const SizedBox(height: AppSpacing.lg),
              BristolTextField(
                controller: _controller,
                maxLength: 40,
                autofocus: true,
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: AppSpacing.lg),
              BristolButton(
                label: 'Enregistrer',
                expand: true,
                onPressed: _save,
              ),
              const SizedBox(height: AppSpacing.sm),
              BristolButton(
                label: 'Annuler',
                variant: BristolButtonVariant.neutral,
                expand: true,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
