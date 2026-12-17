import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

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

/// Génération des flashcards : une animation pendant l'attente, puis la
/// révision si tout va bien, ou un écran d'erreur avec « Réessayer ».
class LoadingScreen extends ConsumerStatefulWidget {
  final String courseName;
  final int cardCount;

  /// Debug uniquement : fait échouer la génération, pour tester l'écran
  /// d'erreur depuis la galerie.
  final bool simulateFailure;

  const LoadingScreen({
    super.key,
    required this.courseName,
    required this.cardCount,
    this.simulateFailure = false,
  });

  @override
  ConsumerState<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends ConsumerState<LoadingScreen>
    with SingleTickerProviderStateMixin {
  /// Durée de la génération simulée, en attendant le back-end.
  static const _fakeDuration = Duration(milliseconds: 2600);

  static const _steps = [
    'Lecture du PDF…',
    'Repérage des notions clés…',
    'Rédaction des questions…',
    'Presque prêt…',
  ];

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: _fakeDuration,
  );

  bool _failed = false;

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
    if (_failed) setState(() => _failed = false);
    _progress.forward(from: 0);

    try {
      final course = await _generateCourse();
      // L'utilisateur a pu annuler pendant l'attente : on ne fait plus rien.
      if (!mounted) return;

      ref.read(coursesProvider.notifier).add(course);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ReviewScreen(course: course)),
      );
    } catch (_) {
      if (!mounted) return;
      _progress.stop();
      setState(() => _failed = true);
    }
  }

  /// Simulation en attendant le back-end : la partie IA remplacera ce
  /// contenu par l'envoi du PDF et la lecture de la réponse.
  Future<Course> _generateCourse() async {
    await Future.delayed(_fakeDuration);
    if (widget.simulateFailure) throw Exception('Échec simulé');

    return Course(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: widget.courseName,
      flashcards: List.generate(
        widget.cardCount,
        (i) => Flashcard(
          question: 'Question ${i + 1} (générée)',
          answer: 'Réponse ${i + 1}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            child: _failed
                ? _ErrorView(
                    key: const ValueKey('error'),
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
  const _ErrorView({super.key, required this.onRetry, required this.onBack});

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
          'Vérifiez votre connexion, puis réessayez. Si le problème continue, essayez avec un autre PDF.',
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: context.colors.textSecondary),
        ),
        const Spacer(),
        BristolButton(
          label: 'Réessayer',
          icon: PhosphorIconsRegular.arrowClockwise,
          expand: true,
          onPressed: onRetry,
        ),
        const SizedBox(height: AppSpacing.sm),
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
