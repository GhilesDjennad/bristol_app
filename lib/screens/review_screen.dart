import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/course.dart';
import '../models/flashcard.dart';
import '../providers/courses_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import '../widgets/bristol_button.dart';
import '../widgets/bristol_icon_button.dart';
import '../widgets/bristol_progress_bar.dart';
import '../widgets/confirm_sheet.dart';
import '../widgets/pressable_scale.dart';
import 'results_screen.dart';

/// Révision : une carte à la fois. On la retourne pour voir la réponse,
/// puis on dit si on savait, avec les boutons ou en glissant la carte.
class ReviewScreen extends ConsumerStatefulWidget {
  final Course course;

  const ReviewScreen({super.key, required this.course});

  /// Raccourci : les cartes du cours révisé.
  List<Flashcard> get flashcards => course.flashcards;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen>
    with TickerProviderStateMixin {
  /// Distance de glissement (en px) au-delà de laquelle la carte part.
  static const _swipeThreshold = 110.0;

  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final CurvedAnimation _flipCurve = CurvedAnimation(
    parent: _flip,
    curve: Curves.easeInOutCubic,
  );
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  final List<bool> _results = [];
  int _index = 0;

  /// `true` quand la carte montre sa réponse.
  bool _revealed = false;

  /// Décalage de la carte pendant un glissement.
  Offset _drag = Offset.zero;

  /// Vrai pendant l'animation de départ d'une carte : on ignore les appuis.
  bool _busy = false;

  /// Rien à perdre (aucune réponse, carte pas retournée) : on peut quitter
  /// sans demander confirmation.
  bool get _canLeaveFreely => _results.isEmpty && !_revealed;

  @override
  void dispose() {
    _flipCurve.dispose();
    _flip.dispose();
    _move.dispose();
    super.dispose();
  }

  void _toggleCard() {
    if (_busy) return;
    setState(() => _revealed = !_revealed);
    _revealed ? _flip.forward() : _flip.reverse();
  }

  /// Anime la carte jusqu'à [target] (retour au centre, ou départ hors écran).
  Future<void> _animateDragTo(Offset target) {
    final animation = _move.drive(
      Tween(begin: _drag, end: target).chain(CurveTween(curve: Curves.easeOut)),
    );
    void listener() => setState(() => _drag = animation.value);
    animation.addListener(listener);
    return _move
        .forward(from: 0)
        .whenComplete(() => animation.removeListener(listener));
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_busy) return;
    // Le mouvement vertical est freiné : la carte glisse surtout de côté.
    setState(() => _drag += Offset(details.delta.dx, details.delta.dy * 0.3));
  }

  void _onPanEnd(DragEndDetails details) {
    if (_busy) return;
    final velocity = details.velocity.pixelsPerSecond.dx;
    if (_drag.dx > _swipeThreshold || velocity > 900) {
      HapticFeedback.lightImpact();
      _answer(true);
    } else if (_drag.dx < -_swipeThreshold || velocity < -900) {
      HapticFeedback.lightImpact();
      _answer(false);
    } else {
      _animateDragTo(Offset.zero);
    }
  }

  /// Enregistre la réponse, fait partir la carte, puis passe à la suivante.
  Future<void> _answer(bool knew) async {
    if (_busy || !_revealed) return;
    _busy = true;

    final width = MediaQuery.sizeOf(context).width;
    await _animateDragTo(Offset((knew ? 1 : -1) * width * 1.4, _drag.dy));
    if (!mounted) return;

    _results.add(knew);
    if (_results.length == widget.flashcards.length) {
      _finish();
      return;
    }

    _flip.value = 0;
    setState(() {
      _index++;
      _revealed = false;
      _drag = Offset.zero;
      _busy = false;
    });
  }

  void _finish() {
    final results = List<bool>.unmodifiable(_results);
    ref
        .read(coursesProvider.notifier)
        .recordAttempt(
          widget.course.id,
          Attempt(date: DateTime.now(), results: results),
        );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ResultsScreen(course: widget.course, results: results),
      ),
    );
  }

  Future<bool> _confirmExit() {
    return showConfirmSheet(
      context,
      title: 'Quitter la révision ?',
      message: 'Votre progression sur cette série ne sera pas enregistrée.',
      confirmLabel: 'Quitter',
      destructive: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.flashcards.length;
    final hint = _revealed
        ? 'Glissez la carte ← ou →, ou utilisez les boutons'
        : 'Touchez la carte pour voir la réponse';

    // PopScope : le bouton retour d'Android passe par la même confirmation
    // que la croix, au lieu de quitter directement.
    return PopScope(
      canPop: _canLeaveFreely,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirmExit();
        if (leave && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.lg,
              AppSpacing.screen,
              AppSpacing.lg,
            ),
            child: Column(
              children: [
                _Header(
                  courseName: widget.course.name,
                  position: _index + 1,
                  total: total,
                  // maybePop respecte le PopScope ci-dessus.
                  onClose: () => Navigator.maybePop(context),
                ),
                const SizedBox(height: AppSpacing.lg),
                BristolProgressBar(
                  value: _index / total,
                  semanticLabel: 'Progression de la série',
                ),
                const SizedBox(height: AppSpacing.xxl),
                Expanded(child: _buildCardArea()),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardArea() {
    final card = widget.flashcards[_index];
    final hasNext = _index + 1 < widget.flashcards.length;

    return Stack(
      children: [
        // La carte suivante, qui dépasse derrière.
        if (hasNext)
          Positioned.fill(
            top: AppSpacing.lg,
            left: AppSpacing.md,
            right: AppSpacing.md,
            child: Transform.rotate(
              angle: -0.04,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadius.xxl),
                ),
              ),
            ),
          ),
        Positioned.fill(
          bottom: AppSpacing.lg,
          // Nouvelle clé à chaque carte : _AppearIn rejoue son animation.
          child: _AppearIn(
            key: ValueKey(_index),
            child: GestureDetector(
              onPanUpdate: _revealed ? _onPanUpdate : null,
              onPanEnd: _revealed ? _onPanEnd : null,
              child: Transform.translate(
                offset: _drag,
                child: Transform.rotate(
                  angle: _drag.dx / 600,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: PressableScale(
                          onPressed: _toggleCard,
                          scale: 0.98,
                          haptic: false,
                          semanticLabel: _revealed
                              ? 'Revoir la question'
                              : 'Voir la réponse',
                          child: _FlipCard(
                            animation: _flipCurve,
                            front: _CardFace.question(card),
                            back: _CardFace.answer(card),
                          ),
                        ),
                      ),
                      _SwipeStamp(dx: _drag.dx, threshold: _swipeThreshold),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return SizedBox(
      height: 64,
      child: AnimatedSwitcher(
        duration: AppMotion.short,
        child: _revealed
            ? Row(
                key: const ValueKey('rate'),
                children: [
                  Expanded(
                    child: BristolButton(
                      label: 'À revoir',
                      icon: PhosphorIconsRegular.x,
                      variant: BristolButtonVariant.danger,
                      size: BristolButtonSize.large,
                      expand: true,
                      onPressed: () => _answer(false),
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
                      onPressed: () => _answer(true),
                    ),
                  ),
                ],
              )
            : BristolButton(
                key: const ValueKey('reveal'),
                label: 'Voir la réponse',
                icon: PhosphorIconsRegular.arrowClockwise,
                size: BristolButtonSize.large,
                expand: true,
                onPressed: _toggleCard,
              ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.courseName,
    required this.position,
    required this.total,
    required this.onClose,
  });

  final String courseName;
  final int position;
  final int total;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;

    return Row(
      children: [
        BristolIconButton(
          icon: PhosphorIconsRegular.x,
          tooltip: 'Quitter la révision',
          onPressed: onClose,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 6,
              ),
              decoration: ShapeDecoration(
                color: c.surface,
                shape: const StadiumBorder(),
              ),
              child: Text(
                courseName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        // Lu « Carte 7 sur 24 » par le lecteur d'écran.
        Semantics(
          label: 'Carte $position sur $total',
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44),
              child: Text.rich(
                TextSpan(
                  text: '$position',
                  children: [
                    TextSpan(
                      text: '/$total',
                      style: TextStyle(color: c.textSecondary),
                    ),
                  ],
                ),
                textAlign: TextAlign.right,
                style: text.titleLarge,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Retourne la carte en 3D : [front] pour la première moitié de la
/// rotation, [back] pour la seconde.
class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.animation,
    required this.front,
    required this.back,
  });

  final Animation<double> animation;
  final Widget front;
  final Widget back;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final angle = animation.value * pi;
        final showBack = angle > pi / 2;
        return Transform(
          alignment: Alignment.center,
          // setEntry(3, 2, …) ajoute la perspective : le bord qui s'éloigne
          // rapetisse, comme une vraie carte.
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          child: showBack
              ? Transform(
                  alignment: Alignment.center,
                  // Sans ce demi-tour, le verso s'afficherait en miroir.
                  transform: Matrix4.identity()..rotateY(pi),
                  child: back,
                )
              : front,
        );
      },
    );
  }
}

/// Une face de carte : violette pour la question, bleu ciel pour la réponse.
class _CardFace extends StatelessWidget {
  const _CardFace.question(this.card) : isAnswer = false;
  const _CardFace.answer(this.card) : isAnswer = true;

  final Flashcard card;
  final bool isAnswer;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    const ink = BristolPalette.ink;

    final mainText = isAnswer ? card.answer : card.question;
    // Les longues réponses passent en plus petit, et la zone défile.
    final mainStyle =
        (mainText.length > 140 ? text.titleMedium : text.headlineSmall)
            ?.copyWith(color: ink);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: isAnswer ? BristolPalette.sky : BristolPalette.violet,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: const ShapeDecoration(
              color: ink,
              shape: StadiumBorder(),
            ),
            child: Text(
              isAnswer ? 'RÉPONSE' : 'QUESTION',
              style: text.labelSmall?.copyWith(color: BristolPalette.lime),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (isAnswer) ...[
            Text(
              card.question,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium?.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(height: 2, color: ink.withValues(alpha: 0.2)),
            const SizedBox(height: AppSpacing.md),
          ],
          Expanded(
            child: SingleChildScrollView(
              child: Text(mainText, style: mainStyle),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(PhosphorIconsRegular.arrowClockwise, size: 16, color: ink),
              const SizedBox(width: AppSpacing.sm),
              Text(
                isAnswer
                    ? 'Touchez pour revoir la question'
                    : 'Touchez pour retourner',
                style: text.labelMedium?.copyWith(color: ink),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Le tampon « JE SAVAIS » ou « À REVOIR » qui apparaît pendant le
/// glissement, de plus en plus net à mesure qu'on approche du seuil.
class _SwipeStamp extends StatelessWidget {
  const _SwipeStamp({required this.dx, required this.threshold});

  final double dx;
  final double threshold;

  @override
  Widget build(BuildContext context) {
    if (dx.abs() < 12) return const SizedBox.shrink();

    final knew = dx > 0;
    final opacity = (dx.abs() / threshold).clamp(0.0, 1.0).toDouble();

    return Positioned(
      top: AppSpacing.xxl,
      left: knew ? null : AppSpacing.xxl,
      right: knew ? AppSpacing.xxl : null,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity,
          child: Transform.rotate(
            angle: knew ? 0.2 : -0.2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: ShapeDecoration(
                color: knew ? BristolPalette.lime : BristolPalette.coral,
                shape: const StadiumBorder(
                  side: BorderSide(color: BristolPalette.ink, width: 2),
                ),
              ),
              child: Text(
                knew ? 'JE SAVAIS' : 'À REVOIR',
                style: context.text.labelLarge?.copyWith(
                  color: BristolPalette.ink,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fait apparaître son enfant en zoomant légèrement (92 % → 100 %).
class _AppearIn extends StatelessWidget {
  const _AppearIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: AppMotion.medium,
      curve: AppMotion.bounce,
      builder: (context, value, child) => Transform.scale(
        scale: value,
        child: Opacity(
          opacity: ((value - 0.92) / 0.08).clamp(0.0, 1.0).toDouble(),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
