import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/course.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'consultation_screen.dart';
import 'import_screen.dart';
import 'settings_screen.dart';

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
        actions: [
          IconButton(
            tooltip: "Paramètres",
            icon: PhosphorIcon(
              PhosphorIconsRegular.gearSix,
              color: colors.onSurface,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SettingsScreen(onResetData: onResetData),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
                      child: Text(
                        "Aucun cours pour l'instant",
                        style: AppTextStyles.body(
                          colors.onSurface.withValues(alpha: 0.6),
                        ),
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
    final meta = course.attempts.isEmpty
        ? "${course.flashcards.length} cartes"
        : "${course.flashcards.length} cartes, dernier score ${course.attempts.last.correctCount}/${course.attempts.last.results.length}";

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              course.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sectionTitle(colors.onSurface),
            ),
            const SizedBox(height: 4),
            Text(
              meta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(
                colors.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
