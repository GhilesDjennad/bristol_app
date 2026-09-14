import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/course.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'loading_screen.dart';

const _pagePadding = 24.0;

class ImportScreen extends StatefulWidget {
  final void Function(Course) onAddCourse;
  final void Function(Course, Attempt) onRecordAttempt;

  const ImportScreen({
    super.key,
    required this.onAddCourse,
    required this.onRecordAttempt,
  });

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  bool _isTextMode = true;
  final _nameController = TextEditingController();
  final _textController = TextEditingController();
  double _cardCount = 10;
  String _difficulty = "Moyen";
  String? _nameError;
  String? _textError;

  @override
  void dispose() {
    _nameController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _onGeneratePressed() {
    final name = _nameController.text.trim();
    final hasNameError = name.isEmpty;
    final hasTextError = _isTextMode && _textController.text.trim().isEmpty;

    setState(() {
      _nameError = hasNameError ? "Donne un nom à ton cours" : null;
      _textError = hasTextError ? "Colle un texte avant de générer" : null;
    });

    if (hasNameError || hasTextError) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => LoadingScreen(
          courseName: name,
          cardCount: _cardCount.round(),
          onAddCourse: widget.onAddCourse,
          onRecordAttempt: widget.onRecordAttempt,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Nouveau cours"),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(_pagePadding, 16, _pagePadding, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              maxLength: 40,
              decoration: InputDecoration(
                hintText: "Nom du cours (ex. Photosynthèse)",
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: border),
                ),
                errorText: _nameError,
                counterStyle: AppTextStyles.caption(
                  colors.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              "Contenu du cours",
              style: AppTextStyles.caption(colors.onSurface),
            ),
            const SizedBox(height: 8),
            _segmentedToggle(
              children: [
                _toggleContent(
                  PhosphorIconsRegular.clipboardText,
                  "Coller du texte",
                  _isTextMode,
                  colors,
                ),
                _toggleContent(
                  PhosphorIconsRegular.uploadSimple,
                  "Importer un fichier",
                  !_isTextMode,
                  colors,
                ),
              ],
              selectedIndex: _isTextMode ? 0 : 1,
              onSelected: (index) => setState(() => _isTextMode = index == 0),
              colors: colors,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            if (_isTextMode)
              TextField(
                controller: _textController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: "Colle ton cours ici...",
                  filled: true,
                  fillColor: colors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: border),
                  ),
                  errorText: _textError,
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 32,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    PhosphorIcon(
                      PhosphorIconsRegular.uploadSimple,
                      size: 28,
                      color: colors.onSurface.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Choisir un fichier (PDF, DOCX)",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(
                        colors.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 32),
            Text(
              "Nombre de cartes : ${_cardCount.round()}",
              style: AppTextStyles.caption(colors.onSurface),
            ),
            const SizedBox(height: 4),
            Slider(
              value: _cardCount,
              min: 5,
              max: 30,
              divisions: 25,
              activeColor: colors.primary,
              onChanged: (value) => setState(() => _cardCount = value),
            ),
            const SizedBox(height: 24),
            Text(
              "Difficulté des questions générées",
              style: AppTextStyles.caption(colors.onSurface),
            ),
            const SizedBox(height: 8),
            _segmentedToggle(
              children: [
                _difficultyContent(
                  "Facile",
                  1,
                  _difficulty == "Facile",
                  colors,
                  isDark,
                ),
                _difficultyContent(
                  "Moyen",
                  2,
                  _difficulty == "Moyen",
                  colors,
                  isDark,
                ),
                _difficultyContent(
                  "Difficile",
                  3,
                  _difficulty == "Difficile",
                  colors,
                  isDark,
                ),
              ],
              selectedIndex: [
                "Facile",
                "Moyen",
                "Difficile",
              ].indexOf(_difficulty),
              onSelected: (index) => setState(
                () => _difficulty = ["Facile", "Moyen", "Difficile"][index],
              ),
              colors: colors,
              isDark: isDark,
            ),
            const SizedBox(height: 32),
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
                onPressed: _onGeneratePressed,
                child: Text(
                  "Générer",
                  style: AppTextStyles.buttonLabel(colors.onPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggleContent(
    IconData icon,
    String label,
    bool isSelected,
    ColorScheme colors,
  ) {
    final fg = isSelected ? colors.onPrimary : colors.onSurface;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PhosphorIcon(icon, color: fg, size: 18),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.caption(fg),
        ),
      ],
    );
  }

  Widget _difficultyContent(
    String label,
    int bars,
    bool isSelected,
    ColorScheme colors,
    bool isDark,
  ) {
    final fg = isSelected ? colors.onPrimary : colors.onSurface;
    final inactive = isSelected
        ? colors.onPrimary.withValues(alpha: 0.35)
        : (isDark ? AppColors.borderDark : AppColors.borderLight);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SignalBars(activeBars: bars, color: fg, inactiveColor: inactive),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.caption(fg)),
      ],
    );
  }

  Widget _segmentedToggle({
    required List<Widget> children,
    required int selectedIndex,
    required void Function(int) onSelected,
    required ColorScheme colors,
    required bool isDark,
  }) {
    return Row(
      children: List.generate(children.length, (index) {
        final isSelected = index == selectedIndex;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelected(index),
            child: Container(
              margin: EdgeInsets.only(left: index == 0 ? 0 : 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? colors.primary : colors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? colors.primary
                      : (isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
              ),
              child: children[index],
            ),
          ),
        );
      }),
    );
  }
}

class _SignalBars extends StatelessWidget {
  final int activeBars;
  final Color color;
  final Color inactiveColor;

  const _SignalBars({
    required this.activeBars,
    required this.color,
    required this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    const heights = [6.0, 10.0, 14.0];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (i) {
        return Container(
          margin: const EdgeInsets.only(left: 2),
          width: 4,
          height: heights[i],
          decoration: BoxDecoration(
            color: i < activeBars ? color : inactiveColor,
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }),
    );
  }
}
