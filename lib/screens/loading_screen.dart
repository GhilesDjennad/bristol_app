import 'dart:async';

import 'package:flutter/material.dart';

import '../models/course.dart';
import '../models/flashcard.dart';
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

class _LoadingScreenState extends State<LoadingScreen> {
  static const _messages = [
    "Analyse du texte...",
    "Création des flashcards...",
    "Presque prêt...",
  ];
  int _messageIndex = 0;
  Timer? _messageTimer;

  @override
  void initState() {
    super.initState();
    _messageTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      setState(() => _messageIndex = (_messageIndex + 1) % _messages.length);
    });

    Future.delayed(const Duration(milliseconds: 2200), () {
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: colors.primary),
            const SizedBox(height: 20),
            Text(
              _messages[_messageIndex],
              style: AppTextStyles.caption(colors.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
