import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/course.dart';
import '../models/flashcard.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'review_screen.dart';

class LoadingScreen extends StatefulWidget {
  final String courseName;
  final int cardCount;
  final void Function(Course) onAddCourse;
  final void Function(Course, Attempt) onRecordAttempt;

  const LoadingScreen({
    super.key,
    required this.courseName,
    required this.cardCount,
    required this.onAddCourse,
    required this.onRecordAttempt,
  });

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  static const _totalDuration = Duration(milliseconds: 2200);
  static const _messages = [
    "Analyse du texte...",
    "Création des flashcards...",
    "Presque prêt...",
  ];

  int _messageIndex = 0;
  Timer? _messageTimer;

  late final AnimationController _progressController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    _progressController = AnimationController(
      duration: _totalDuration,
      vsync: this,
    )..forward();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..repeat(reverse: true);

    _messageTimer = Timer.periodic(_totalDuration ~/ _messages.length, (_) {
      if (_messageIndex < _messages.length - 1) {
        setState(() => _messageIndex++);
      }
    });

    Future.delayed(_totalDuration, () {
      if (!mounted) return;
      _messageTimer?.cancel();

      // TODO étape 4 : remplacer par le vrai appel au backend (extraction + Groq)
      final course = Course(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: widget.courseName,
        flashcards: List.generate(
          widget.cardCount,
          (i) => Flashcard(
            question: "Question ${i + 1} (générée)",
            answer: "Réponse ${i + 1}",
          ),
        ),
      );
      widget.onAddCourse(course);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ReviewScreen(
            flashcards: course.flashcards,
            course: course,
            onFinished: widget.onRecordAttempt,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 1.0 + (_pulseController.value * 0.08);
                  return Transform.scale(scale: scale, child: child);
                },
                child: Container(
                  width: 88,
                  height: 88,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primary.withValues(alpha: 0.12),
                  ),
                  child: PhosphorIcon(
                    PhosphorIconsRegular.sparkle,
                    size: 40,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                widget.courseName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.screenTitle(colors.onSurface),
              ),
              const SizedBox(height: 4),
              Text(
                "${widget.cardCount} flashcards en préparation",
                style: AppTextStyles.caption(
                  colors.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 32),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: AnimatedBuilder(
                  animation: _progressController,
                  builder: (context, _) => LinearProgressIndicator(
                    value: _progressController.value,
                    minHeight: 6,
                    backgroundColor: border,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  _messages[_messageIndex],
                  key: ValueKey(_messageIndex),
                  style: AppTextStyles.body(
                    colors.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
