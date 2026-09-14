import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/course.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final List<Course> _courses = [];

  void _addCourse(Course course) {
    setState(() => _courses.add(course));
  }

  void _recordAttempt(Course course, Attempt attempt) {
    setState(() {
      final index = _courses.indexWhere((c) => c.id == course.id);
      if (index != -1) {
        _courses[index] = Course(
          id: course.id,
          name: _courses[index].name,
          flashcards: _courses[index].flashcards,
          attempts: [..._courses[index].attempts, attempt],
        );
      }
    });
  }

  void _renameCourse(Course course, String newName) {
    setState(() {
      final index = _courses.indexWhere((c) => c.id == course.id);
      if (index != -1) {
        _courses[index] = Course(
          id: course.id,
          name: newName,
          flashcards: _courses[index].flashcards,
          attempts: _courses[index].attempts,
        );
      }
    });
  }

  void _deleteCourse(Course course) {
    setState(() => _courses.removeWhere((c) => c.id == course.id));
  }

  void _resetData() {
    setState(() => _courses.clear());
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Bristol',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: HomeScreen(
        courses: _courses,
        onAddCourse: _addCourse,
        onRecordAttempt: _recordAttempt,
        onRenameCourse: _renameCourse,
        onDeleteCourse: _deleteCourse,
        onResetData: _resetData,
      ),
    );
  }
}
