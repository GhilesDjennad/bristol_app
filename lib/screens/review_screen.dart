import 'dart:math';

import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/progress_dots.dart';

class ReviewScreen extends StatefulWidget {
  final List<Flashcard> flashcards;

  const ReviewScreen({super.key, required this.flashcards});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isFlipped = false;
  late final AnimationController _flipController;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flipCard() {
    setState(() => _isFlipped = !_isFlipped);
    _isFlipped ? _flipController.forward() : _flipController.reverse();
  }

  void _nextCard() {
    setState(() {
      _currentIndex++;
      _isFlipped = false;
    });
    _flipController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_currentIndex >= widget.flashcards.length) {
      return const Scaffold(body: Center(child: Text("Terminé !")));
    }

    final card = widget.flashcards[_currentIndex];
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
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
              const Spacer(),
              GestureDetector(
                onTap: _flipCard,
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
                              ),
                            )
                          : _buildFace(card.question, surface, textColor),
                    );
                  },
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ratingButton(
                    "Difficile",
                    isDark
                        ? AppColors.ratingHardDark
                        : AppColors.ratingHardLight,
                  ),
                  _ratingButton(
                    "Moyen",
                    isDark ? AppColors.accentDark : AppColors.accentLight,
                  ),
                  _ratingButton(
                    "Facile",
                    isDark
                        ? AppColors.ratingEasyDark
                        : AppColors.ratingEasyLight,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFace(String text, Color background, Color textColor) {
    return Container(
      width: 300,
      height: 380,
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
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

  Widget _ratingButton(String label, Color color) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: _nextCard,
      child: Text(label, style: AppTextStyles.buttonLabel(color)),
    );
  }
}
