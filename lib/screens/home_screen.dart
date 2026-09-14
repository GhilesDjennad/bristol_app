import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/course.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'consultation_screen.dart';
import 'import_screen.dart';
import 'settings_screen.dart';

const _pagePadding = 24.0;

class HomeScreen extends StatelessWidget {
  final List<Course> courses;
  final void Function(Course) onAddCourse;
  final void Function(Course, Attempt) onRecordAttempt;
  final void Function(Course, String) onRenameCourse;
  final void Function(Course) onDeleteCourse;
  final VoidCallback onResetData;

  const HomeScreen({
    super.key,
    required this.courses,
    required this.onAddCourse,
    required this.onRecordAttempt,
    required this.onRenameCourse,
    required this.onDeleteCourse,
    required this.onResetData,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Bristol",
          style: AppTextStyles.screenTitle(colors.onSurface),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        titleSpacing: _pagePadding,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: "Paramètres",
              icon: PhosphorIcon(
                PhosphorIconsRegular.gearSix,
                color: colors.onSurface,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SettingsScreen(onResetData: onResetData),
                ),
              ),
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
            Text(
              "Tes cours",
              style: AppTextStyles.caption(
                colors.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: courses.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PhosphorIcon(
                            PhosphorIconsRegular.cardsThree,
                            size: 48,
                            color: colors.onSurface.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Aucun cours pour l'instant",
                            style: AppTextStyles.body(
                              colors.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: courses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final course = courses[index];
                        return _CourseCard(
                          course: course,
                          isDark: isDark,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ConsultationScreen(
                                course: course,
                                onFinished: onRecordAttempt,
                                onRenameCourse: onRenameCourse,
                                onDeleteCourse: onDeleteCourse,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: colors.primary,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ImportScreen(
              onAddCourse: onAddCourse,
              onRecordAttempt: onRecordAttempt,
            ),
          ),
        ),
        child: PhosphorIcon(
          PhosphorIconsRegular.plus,
          color: colors.onPrimary,
          size: 24,
        ),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Course course;
  final bool isDark;
  final VoidCallback onTap;

  const _CourseCard({
    required this.course,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasAttempts = course.attempts.isNotEmpty;
    final subtitle = hasAttempts
        ? "Révisé le ${_formatDate(course.attempts.last.date)}"
        : "Pas encore révisé";

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sectionTitle(colors.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(
                      colors.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            if (hasAttempts) ...[
              const SizedBox(width: 12),
              _ScoreCircle(
                correct: course.attempts.last.correctCount,
                total: course.attempts.last.results.length,
              ),
            ],
          ],
        ),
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
}

class _ScoreCircle extends StatelessWidget {
  final int correct;
  final int total;

  const _ScoreCircle({required this.correct, required this.total});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.primary),
      child: Text(
        "$correct/$total",
        style: AppTextStyles.caption(colors.onPrimary),
      ),
    );
  }
}
