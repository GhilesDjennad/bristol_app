import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/course.dart';
import '../models/flashcard.dart';
import '../providers/courses_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/progress_dots.dart';

const _pagePadding = 24.0;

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
  static const _threshold = 100.0;

  int _currentIndex = 0;
  bool _isFlipped = false;
  Offset _dragOffset = Offset.zero;
  final List<bool> _results = [];

  late final AnimationController _flipController;
  late final AnimationController _dragController;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _dragController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    _dragController.dispose();
    super.dispose();
  }

  void _flipCard() {
    setState(() => _isFlipped = !_isFlipped);
    _isFlipped ? _flipController.forward() : _flipController.reverse();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() => _dragOffset += details.delta);
  }

  void _onPanEnd(DragEndDetails details) {
    if (_dragOffset.dx > _threshold) {
      _resolveDrag(const Offset(600, 0), true);
    } else if (_dragOffset.dx < -_threshold) {
      _resolveDrag(const Offset(-600, 0), false);
    } else {
      _resolveDrag(Offset.zero, null);
    }
  }

  void _resolveDrag(Offset target, bool? isCorrect) {
    final animation = Tween<Offset>(
      begin: _dragOffset,
      end: target,
    ).animate(CurvedAnimation(parent: _dragController, curve: Curves.easeOut));
    void listener() => setState(() => _dragOffset = animation.value);
    animation.addListener(listener);
    _dragController.forward(from: 0).whenComplete(() {
      animation.removeListener(listener);
      if (isCorrect == null) return;

      setState(() {
        _results.add(isCorrect);
        _currentIndex++;
        _isFlipped = false;
        _dragOffset = Offset.zero;
      });
      _flipController.reset();

      if (_currentIndex >= widget.flashcards.length) {
        ref
            .read(coursesProvider.notifier)
            .recordAttempt(
              widget.course.id,
              Attempt(date: DateTime.now(), results: List<bool>.from(_results)),
            );
      }
    });
  }

  Color? _revealColor(bool isDark) {
    final dx = _dragOffset.dx;
    if (dx > 20) {
      final c = isDark ? AppColors.ratingEasyDark : AppColors.ratingEasyLight;
      return c.withValues(alpha: (dx / _threshold).clamp(0.0, 0.55).toDouble());
    } else if (dx < -20) {
      final c = isDark ? AppColors.ratingHardDark : AppColors.ratingHardLight;
      return c.withValues(
        alpha: (-dx / _threshold).clamp(0.0, 0.55).toDouble(),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;

    if (_currentIndex >= widget.flashcards.length) {
      final correctCount = _results.where((r) => r).length;
      final incorrectCount = _results.length - correctCount;

      return Scaffold(
        appBar: AppBar(
          title: const Text("Résultats"),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              _pagePadding,
              8,
              _pagePadding,
              24,
            ),
            child: Column(
              children: [
                _ScoreSummary(
                  correctCount: correctCount,
                  incorrectCount: incorrectCount,
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView.separated(
                    itemCount: widget.flashcards.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _ResultCard(
                      card: widget.flashcards[index],
                      wasCorrect: _results[index],
                      isDark: isDark,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () =>
                        Navigator.popUntil(context, (route) => route.isFirst),
                    child: Text(
                      "Retour à l'accueil",
                      style: AppTextStyles.buttonLabel(colors.onPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final card = widget.flashcards[_currentIndex];
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;

    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - _pagePadding * 2).clamp(240.0, 340.0);
    final cardHeight = cardWidth * 380 / 300;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _pagePadding,
            vertical: 16,
          ),
          child: Column(
            children: [
              SizedBox(
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: PhosphorIcon(
                          PhosphorIconsRegular.x,
                          color: textColor,
                        ),
                        onPressed: () => _confirmExit(context),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ProgressDots(
                          total: widget.flashcards.length,
                          current: _currentIndex,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "${_currentIndex + 1}/${widget.flashcards.length}",
                          style: AppTextStyles.caption(textColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _flipCard,
                onPanUpdate: _isFlipped ? _onPanUpdate : null,
                onPanEnd: _isFlipped ? _onPanEnd : null,
                child: Transform.translate(
                  offset: _dragOffset,
                  child: Transform.rotate(
                    angle: _dragOffset.dx / 400,
                    child: AnimatedBuilder(
                      animation: _flipController,
                      builder: (context, child) {
                        final angle = _flipController.value * pi;
                        final showBack = angle > pi / 2;
                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(angle),
                          child: showBack
                              ? Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()..rotateY(pi),
                                  child: _buildFace(
                                    card.answer,
                                    surface,
                                    textColor,
                                    isDark,
                                    cardWidth,
                                    cardHeight,
                                  ),
                                )
                              : _buildFace(
                                  card.question,
                                  surface,
                                  textColor,
                                  isDark,
                                  cardWidth,
                                  cardHeight,
                                ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmExit(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Quitter la révision ?",
                  style: AppTextStyles.sectionTitle(colors.onSurface),
                ),
                const SizedBox(height: 8),
                Text(
                  "Ta progression sur cette série ne sera pas enregistrée.",
                  style: AppTextStyles.body(
                    colors.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: Text(
                      "Quitter",
                      style: AppTextStyles.buttonLabel(colors.onPrimary),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Annuler",
                      style: AppTextStyles.buttonLabel(colors.onSurface),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFace(
    String text,
    Color background,
    Color textColor,
    bool isDark,
    double width,
    double height,
  ) {
    final reveal = _revealColor(isDark);
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: reveal != null
            ? Color.alphaBlend(reveal, background)
            : background,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.flashcardFront(textColor),
      ),
    );
  }
}

class _ScoreSummary extends StatelessWidget {
  final int correctCount;
  final int incorrectCount;

  const _ScoreSummary({
    required this.correctCount,
    required this.incorrectCount,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = correctCount + incorrectCount;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "$correctCount réponse${correctCount != 1 ? 's' : ''} correcte${correctCount != 1 ? 's' : ''}",
              style: AppTextStyles.body(colors.onSurface),
            ),
            const SizedBox(height: 4),
            Text(
              "$incorrectCount réponse${incorrectCount != 1 ? 's' : ''} incorrecte${incorrectCount != 1 ? 's' : ''}",
              style: AppTextStyles.body(
                colors.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.primary,
          ),
          child: Text(
            "$correctCount/$total",
            style: AppTextStyles.sectionTitle(colors.onPrimary),
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatefulWidget {
  final Flashcard card;
  final bool wasCorrect;
  final bool isDark;

  const _ResultCard({
    required this.card,
    required this.wasCorrect,
    required this.isDark,
  });

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final statusColor = widget.wasCorrect
        ? (widget.isDark ? AppColors.ratingEasyDark : AppColors.ratingEasyLight)
        : (widget.isDark
              ? AppColors.ratingHardDark
              : AppColors.ratingHardLight);
    final border = widget.isDark ? AppColors.borderDark : AppColors.borderLight;

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor.withValues(alpha: 0.15),
                  ),
                  child: PhosphorIcon(
                    widget.wasCorrect
                        ? PhosphorIconsRegular.check
                        : PhosphorIconsRegular.x,
                    color: statusColor,
                    size: 14,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.card.question,
                    style: AppTextStyles.sectionTitle(colors.onSurface),
                  ),
                ),
                PhosphorIcon(
                  _expanded
                      ? PhosphorIconsRegular.caretUp
                      : PhosphorIconsRegular.caretDown,
                  color: colors.onSurface.withValues(alpha: 0.4),
                  size: 16,
                ),
              ],
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              crossFadeState: _expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(height: 1, color: border),
                    const SizedBox(height: 12),
                    Text(
                      "Réponse",
                      style: AppTextStyles.caption(
                        colors.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.card.answer,
                      style: AppTextStyles.body(
                        colors.onSurface.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
