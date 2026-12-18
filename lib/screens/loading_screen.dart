import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../data/flashcards_api.dart';
import '../models/course.dart';
import '../models/flashcard.dart';
import '../providers/courses_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import '../utils/formatters.dart';
import '../widgets/bristol_button.dart';
import '../widgets/bristol_progress_bar.dart';
import 'review_screen.dart';

class LoadingScreen extends ConsumerStatefulWidget {
  final String courseName;
  final int cardCount;

  /// Crée les cartes : appelée à l'ouverture, puis à chaque « Réessayer ».
  final Future<List<Flashcard>> Function() generate;

  const LoadingScreen({
    super.key,
    required this.courseName,
    required this.cardCount,
    required this.generate,
  });

  @override
  ConsumerState<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends ConsumerState<LoadingScreen>
    with SingleTickerProviderStateMixin {
  /// On ne connaît pas l'avancement réel du serveur. La barre avance donc vite
  /// au début, puis ralentit, sans jamais atteindre la fin toute seule.
  static const _fillDuration = Duration(seconds: 20);
  static const _fillTarget = 0.95;

  static const _steps = [
    'Lecture du PDF…',
    'Repérage des notions clés…',
    'Rédaction des questions…',
    'Presque prêt…',
  ];

  late final AnimationController _progress = AnimationController(vsync: this);

  /// L'échec à afficher, ou `null` pendant l'attente.
  GenerationException? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  /// Lance (ou relance) la génération.
  Future<void> _start() async {
    // Pas de setState au premier lancement : il est interdit dans initState.
    if (_error != null) setState(() => _error = null);
    _progress.value = 0;
    _progress.animateTo(
      _fillTarget,
      duration: _fillDuration,
      curve: Curves.easeOutCubic,
    );

    try {
      final flashcards = await widget.generate();
      // L'utilisateur a pu annuler pendant l'attente : on ne fait plus rien.
      if (!mounted) return;

      final course = Course(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: widget.courseName,
        flashcards: flashcards,
      );
      ref.read(coursesProvider.notifier).add(course);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ReviewScreen(course: course)),
      );
    } on GenerationException catch (error) {
      _fail(error);
    } catch (_) {
      // Imprévu, par exemple un PDF supprimé entre-temps.
      _fail(
        const GenerationException('Réessayez, ou choisissez un autre PDF.'),
      );
    }
  }

  void _fail(GenerationException error) {
    if (!mounted) return;
    _progress.stop();
    setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.lg,
            AppSpacing.screen,
            AppSpacing.lg,
          ),
          // Fondu entre l'attente et l'erreur.
          child: AnimatedSwitcher(
            duration: AppMotion.medium,
            child: error != null
                ? _ErrorView(
                    key: const ValueKey('error'),
                    error: error,
                    onRetry: _start,
                    onBack: () => Navigator.pop(context),
                  )
                : _WaitingView(
                    key: const ValueKey('waiting'),
                    courseName: widget.courseName,
                    cardCount: widget.cardCount,
                    progress: _progress,
                    steps: _steps,
                    onCancel: () => Navigator.pop(context),
                  ),
          ),
        ),
      ),
    );
  }
}

class _WaitingView extends StatelessWidget {
  const _WaitingView({
    super.key,
    required this.courseName,
    required this.cardCount,
    required this.progress,
    required this.steps,
    required this.onCancel,
  });

  final String courseName;
  final int cardCount;
  final Animation<double> progress;
  final List<String> steps;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final text = context.text;

    return Column(
      children: [
        const Spacer(),
        const _ShufflingCards(),
        const SizedBox(height: 40),
        Text(
          courseName,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${formatCount(cardCount, 'flashcard')} en préparation',
          style: text.bodyMedium?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xxxl),
        // La barre et l'étape suivent l'avancement de la même animation :
        // l'étape affichée dépend du pourcentage atteint.
        AnimatedBuilder(
          animation: progress,
          builder: (context, _) {
            final reached = (progress.value * steps.length).floor();
            final index = reached < steps.length ? reached : steps.length - 1;
            return Column(
              children: [
                BristolProgressBar(
                  value: progress.value,
                  semanticLabel: 'Génération des flashcards',
                ),
                const SizedBox(height: AppSpacing.lg),
                AnimatedSwitcher(
                  duration: AppMotion.short,
                  child: Text(
                    steps[index],
                    key: ValueKey(index),
                    style: text.bodyMedium,
                  ),
                ),
              ],
            );
          },
        ),
        const Spacer(),
        BristolButton(
          label: 'Annuler',
          variant: BristolButtonVariant.neutral,
          expand: true,
          onPressed: onCancel,
        ),
      ],
    );
  }
}

/// Trois cartes de couleur qui se balancent doucement pendant l'attente.
class _ShufflingCards extends StatefulWidget {
  const _ShufflingCards();

  @override
  State<_ShufflingCards> createState() => _ShufflingCardsState();
}

class _ShufflingCardsState extends State<_ShufflingCards>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Réglage « Supprimer les animations » du téléphone : cartes immobiles.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Purement décoratif : le lecteur d'écran l'ignore.
    return ExcludeSemantics(
      child: SizedBox(
        width: 240,
        height: 190,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_controller.value);
            return Stack(
              alignment: Alignment.center,
              children: [
                _card(
                  BristolPalette.coral,
                  angle: -0.30 + 0.12 * t,
                  dx: -36 + 10 * t,
                ),
                _card(
                  BristolPalette.violet,
                  angle: 0.28 - 0.12 * t,
                  dx: 36 - 10 * t,
                ),
                _card(
                  BristolPalette.lime,
                  angle: -0.04 + 0.08 * t,
                  dy: -8 * t,
                  child: Icon(
                    PhosphorIconsRegular.sparkle,
                    size: 36,
                    color: BristolPalette.ink,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _card(
    Color color, {
    double angle = 0,
    double dx = 0,
    double dy = 0,
    Widget? child,
  }) {
    return Transform.translate(
      offset: Offset(dx, dy),
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 112,
          height: 150,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onBack,
  });

  final GenerationException error;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final text = context.text;

    return Column(
      children: [
        const Spacer(),
        Container(
          width: 88,
          height: 88,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: BristolPalette.coral,
            shape: BoxShape.circle,
          ),
          child: Icon(
            PhosphorIconsRegular.warningCircle,
            size: 44,
            color: BristolPalette.ink,
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        // liveRegion : le lecteur d'écran annonce l'erreur dès qu'elle apparaît.
        Semantics(
          liveRegion: true,
          child: Text(
            'La génération a échoué',
            textAlign: TextAlign.center,
            style: text.headlineMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          error.message,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: context.colors.textSecondary),
        ),
        const Spacer(),
        // Inutile de renvoyer un PDF que le serveur a refusé.
        if (error.canRetry) ...[
          BristolButton(
            label: 'Réessayer',
            icon: PhosphorIconsRegular.arrowClockwise,
            expand: true,
            onPressed: onRetry,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        BristolButton(
          label: "Retour à l'accueil",
          variant: BristolButtonVariant.neutral,
          expand: true,
          onPressed: onBack,
        ),
      ],
    );
  }
}
