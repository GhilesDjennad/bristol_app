import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/course.dart';
import '../models/flashcard.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import '../utils/formatters.dart';
import '../widgets/bristol_button.dart';
import '../widgets/bristol_card.dart';
import '../widgets/bristol_chip.dart';
import '../widgets/bristol_icon_button.dart';
import 'review_screen.dart';

/// Résultats d'une session : le score, puis les cartes à revoir et les
/// cartes sues, dépliables pour relire la réponse.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, required this.course, required this.results});

  final Course course;

  /// Une valeur par carte, dans l'ordre : `true` = « Je savais ».
  final List<bool> results;

  @override
  Widget build(BuildContext context) {
    final cards = course.flashcards;
    final missed = [
      for (var i = 0; i < cards.length; i++)
        if (!results[i]) cards[i],
    ];
    final known = [
      for (var i = 0; i < cards.length; i++)
        if (results[i]) cards[i],
    ];

    void goHome() => Navigator.popUntil(context, (route) => route.isFirst);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.lg,
                  AppSpacing.screen,
                  AppSpacing.xxl,
                ),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          course.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleLarge,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      BristolIconButton(
                        icon: PhosphorIconsRegular.x,
                        tooltip: "Retour à l'accueil",
                        onPressed: goHome,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _ScoreCard(correct: known.length, total: cards.length),
                  if (missed.isNotEmpty) ...[
                    _SectionTitle(label: 'À revoir', count: missed.length),
                    for (final card in missed)
                      _ResultTile(card: card, knew: false),
                  ],
                  if (known.isNotEmpty) ...[
                    _SectionTitle(label: 'Je savais', count: known.length),
                    for (final card in known)
                      _ResultTile(card: card, knew: true),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BristolButton(
                    label: "Retour à l'accueil",
                    expand: true,
                    onPressed: goHome,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  BristolButton(
                    label: 'Recommencer la série',
                    icon: PhosphorIconsRegular.arrowClockwise,
                    variant: BristolButtonVariant.neutral,
                    expand: true,
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReviewScreen(course: course),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La grande carte du score. Sa couleur et son titre dépendent du résultat,
/// et le score « défile » de 0 jusqu'à sa valeur.
class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.correct, required this.total});

  final int correct;
  final int total;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    const ink = BristolPalette.ink;
    final rate = total == 0 ? 0.0 : correct / total;
    final missed = total - correct;

    // Un switch sur des intervalles (motifs relationnels de Dart 3).
    final (color, title) = switch (rate) {
      >= 0.8 => (BristolPalette.lime, 'Excellent\u00A0!'),
      >= 0.5 => (BristolPalette.violet, 'Bien joué'),
      _ => (BristolPalette.coral, 'À retravailler'),
    };

    final countUp = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 900);

    return BristolCard(
      color: color,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BristolChip.onFill(label: 'Session terminée'),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: text.headlineMedium?.copyWith(color: ink)),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Semantics(
                label: '$correct sur $total',
                child: ExcludeSemantics(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: correct.toDouble()),
                    duration: countUp,
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => Text(
                      '${value.round()}/$total',
                      style: text.displayLarge?.copyWith(color: ink),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                formatPercent(rate),
                style: text.headlineMedium?.copyWith(color: ink),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${formatCount(correct, 'carte')} ${correct > 1 ? 'sues' : 'sue'}'
            ' · $missed à revoir',
            style: text.bodyMedium?.copyWith(
              color: ink,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxl,
        bottom: AppSpacing.md,
      ),
      child: Semantics(
        header: true,
        child: Text('$label · $count', style: context.text.titleLarge),
      ),
    );
  }
}

/// Une carte de la session : la question, et la réponse quand on la déplie.
class _ResultTile extends StatefulWidget {
  const _ResultTile({required this.card, required this.knew});

  final Flashcard card;
  final bool knew;

  @override
  State<_ResultTile> createState() => _ResultTileState();
}

class _ResultTileState extends State<_ResultTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: BristolCard(
        onPressed: () => setState(() => _expanded = !_expanded),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: widget.knew
                        ? BristolPalette.lime
                        : BristolPalette.coral,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.knew
                        ? PhosphorIconsRegular.check
                        : PhosphorIconsRegular.x,
                    size: 16,
                    color: BristolPalette.ink,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(widget.card.question, style: text.titleSmall),
                ),
                const SizedBox(width: AppSpacing.sm),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: AppMotion.short,
                  child: Icon(
                    PhosphorIconsRegular.caretDown,
                    size: 18,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
            // AnimatedSize : la carte s'agrandit en douceur pour montrer
            // la réponse, au lieu de sauter.
            AnimatedSize(
              duration: AppMotion.short,
              curve: AppMotion.standard,
              alignment: Alignment.topCenter,
              child: _expanded
                  ? Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.md,
                        left: 40,
                      ),
                      child: Text(
                        widget.card.answer,
                        style: text.bodyMedium?.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
