import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/course.dart';
import '../models/flashcard.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'review_screen.dart';

const _pagePadding = 24.0;

class ConsultationScreen extends StatefulWidget {
  final Course course;
  final void Function(Course, Attempt) onFinished;
  final void Function(Course, String) onRenameCourse;
  final void Function(Course) onDeleteCourse;

  const ConsultationScreen({
    super.key,
    required this.course,
    required this.onFinished,
    required this.onRenameCourse,
    required this.onDeleteCourse,
  });

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  late Course _course = widget.course;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final hardColor = isDark
        ? AppColors.ratingHardDark
        : AppColors.ratingHardLight;
    final reversedAttempts = _course.attempts.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: "Supprimer",
              icon: PhosphorIcon(PhosphorIconsRegular.trash, color: hardColor),
              onPressed: _confirmDelete,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _pagePadding,
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: _showRenameDialog,
              borderRadius: BorderRadius.circular(8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      _course.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.screenTitle(colors.onSurface),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: PhosphorIcon(
                      PhosphorIconsRegular.pencilSimple,
                      size: 18,
                      color: colors.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (reversedAttempts.isNotEmpty) ...[
              Text(
                "Historique",
                style: AppTextStyles.caption(
                  colors.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160),
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: border),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        for (int i = 0; i < reversedAttempts.length; i++) ...[
                          if (i > 0) Divider(height: 1, color: border),
                          _AttemptRow(
                            attempt: reversedAttempts[i],
                            isDark: isDark,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 72),
                itemCount: _course.flashcards.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _ConsultCard(
                  card: _course.flashcards[index],
                  isDark: isDark,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colors.primary,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReviewScreen(
              flashcards: _course.flashcards,
              course: _course,
              onFinished: widget.onFinished,
            ),
          ),
        ),
        icon: PhosphorIcon(
          PhosphorIconsRegular.arrowClockwise,
          color: colors.onPrimary,
          size: 18,
        ),
        label: Text(
          "Réviser",
          style: AppTextStyles.buttonLabel(colors.onPrimary),
        ),
      ),
    );
  }

  void _showRenameDialog() {
    final controller = TextEditingController(text: _course.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Renommer le cours"),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                widget.onRenameCourse(_course, newName);
                setState(() {
                  _course = Course(
                    id: _course.id,
                    name: newName,
                    flashcards: _course.flashcards,
                    attempts: _course.attempts,
                  );
                });
              }
              Navigator.pop(context);
            },
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  void _confirmDelete() {
    final hardColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.ratingHardDark
        : AppColors.ratingHardLight;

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
                  "Supprimer ce cours ?",
                  style: AppTextStyles.sectionTitle(colors.onSurface),
                ),
                const SizedBox(height: 8),
                Text(
                  "« ${_course.name} » et tout son historique seront définitivement supprimés.",
                  style: AppTextStyles.body(
                    colors.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: hardColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      widget.onDeleteCourse(_course);
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: Text(
                      "Supprimer",
                      style: AppTextStyles.buttonLabel(Colors.white),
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
}

class _AttemptRow extends StatelessWidget {
  final Attempt attempt;
  final bool isDark;

  const _AttemptRow({required this.attempt, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final scoreColor = isDark ? AppColors.accentDark : AppColors.accentLight;
    final percentage = attempt.results.isEmpty
        ? 0
        : (attempt.correctCount / attempt.results.length * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatDate(attempt.date),
                style: AppTextStyles.body(colors.onSurface),
              ),
              const SizedBox(height: 2),
              Text(
                _formatTime(attempt.date),
                style: AppTextStyles.caption(
                  colors.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: scoreColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "${attempt.correctCount}/${attempt.results.length} ($percentage %)",
              style: AppTextStyles.caption(scoreColor),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      "jan.",
      "fév.",
      "mars",
      "avr.",
      "mai",
      "juin",
      "juil.",
      "août",
      "sept.",
      "oct.",
      "nov.",
      "déc.",
    ];
    return "${date.day} ${months[date.month - 1]}";
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return "${hour}h$minute";
  }
}

class _ConsultCard extends StatefulWidget {
  final Flashcard card;
  final bool isDark;

  const _ConsultCard({required this.card, required this.isDark});

  @override
  State<_ConsultCard> createState() => _ConsultCardState();
}

class _ConsultCardState extends State<_ConsultCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
