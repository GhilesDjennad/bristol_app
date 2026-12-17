import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import '../utils/formatters.dart';
import '../widgets/bristol_button.dart';
import '../widgets/bristol_card.dart';
import '../widgets/bristol_icon_button.dart';
import '../widgets/bristol_segmented_control.dart';
import 'loading_screen.dart';

/// Nouveau cours : choisir le PDF, le nommer, régler la génération.
class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  static const _minCards = 5;
  static const _maxCards = 30;
  static const _cardStep = 5;

  final _nameController = TextEditingController();
  PlatformFile? _pdf;
  int _cardCount = 10;
  String _difficulty = 'Moyen';

  bool get _canGenerate =>
      _pdf != null && _nameController.text.trim().isNotEmpty;

  /// Le petit texte sous le bouton : ce qui manque encore pour continuer.
  String get _hint {
    if (_pdf == null) return 'Choisissez un PDF pour continuer.';
    if (_nameController.text.trim().isEmpty) {
      return 'Donnez un nom à votre cours.';
    }
    return 'Tout est prêt.';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
      );
      if (files.isEmpty) return; // l'utilisateur a fermé le sélecteur

      final file = files.first;
      setState(() {
        _pdf = file;
        // On propose le nom du fichier comme nom du cours, sans jamais
        // écraser un nom déjà tapé.
        if (_nameController.text.trim().isEmpty) {
          _nameController.text = _courseNameFromFile(file.name);
        }
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible d'ouvrir ce fichier.")),
      );
    }
  }

  void _generate() {
    // Partie IA (plus tard) : envoyer _pdf au back-end, avec _cardCount
    // et _difficulty.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => LoadingScreen(
          courseName: _nameController.text.trim(),
          cardCount: _cardCount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.lg,
                  AppSpacing.screen,
                  AppSpacing.xxl,
                ),
                children: [
                  Row(
                    children: [
                      BristolIconButton(
                        icon: PhosphorIconsRegular.arrowLeft,
                        tooltip: 'Retour',
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            'Nouveau cours',
                            style: text.headlineMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const _Label('Votre cours en PDF'),
                  _PdfPicker(
                    file: _pdf,
                    onPick: _pickPdf,
                    onRemove: () => setState(() => _pdf = null),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const _Label('Nom du cours'),
                  _NameField(
                    controller: _nameController,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const _Label('Nombre de cartes'),
                  _CardCountStepper(
                    value: _cardCount,
                    min: _minCards,
                    max: _maxCards,
                    step: _cardStep,
                    onChanged: (value) => setState(() => _cardCount = value),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const _Label('Difficulté des questions'),
                  BristolSegmentedControl<String>(
                    selected: _difficulty,
                    onChanged: (value) => setState(() => _difficulty = value),
                    segments: const [
                      BristolSegment(value: 'Facile', label: 'Facile'),
                      BristolSegment(value: 'Moyen', label: 'Moyen'),
                      BristolSegment(value: 'Difficile', label: 'Difficile'),
                    ],
                  ),
                ],
              ),
            ),
            // Hors de la liste : le bouton reste visible en bas, et remonte
            // au-dessus du clavier quand on tape le nom.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BristolButton(
                    label: 'Générer les flashcards',
                    icon: PhosphorIconsRegular.sparkle,
                    size: BristolButtonSize.large,
                    expand: true,
                    onPressed: _canGenerate ? _generate : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _hint,
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// « cours_photosynthese-2024.pdf » → « cours photosynthese 2024 »,
/// coupé à 40 caractères (la limite du champ).
String _courseNameFromFile(String fileName) {
  final name = fileName
      .replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '')
      .replaceAll(RegExp(r'[_\-]+'), ' ')
      .trim();
  return name.length <= 40 ? name : name.substring(0, 40).trim();
}

/// Titre d'une section du formulaire.
class _Label extends StatelessWidget {
  const _Label(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        bottom: AppSpacing.sm,
      ),
      child: Text(label, style: context.text.titleSmall),
    );
  }
}

/// Zone du PDF : un grand bouton tant qu'aucun fichier n'est choisi,
/// puis une carte qui montre le fichier, avec un bouton pour le retirer.
class _PdfPicker extends StatelessWidget {
  const _PdfPicker({
    required this.file,
    required this.onPick,
    required this.onRemove,
  });

  final PlatformFile? file;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final file = this.file;

    if (file == null) {
      return BristolCard(
        radius: AppRadius.lg,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xxl,
        ),
        onPressed: onPick,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: BristolPalette.lime,
                shape: BoxShape.circle,
              ),
              child: Icon(
                PhosphorIconsRegular.filePdf,
                size: 28,
                color: BristolPalette.ink,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Choisir un PDF', style: text.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Bristol en tirera vos flashcards',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ],
        ),
      );
    }

    return BristolCard(
      radius: AppRadius.lg,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: BristolPalette.coral,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              PhosphorIconsRegular.filePdf,
              color: BristolPalette.ink,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(switch (file.lengthSync()) {
                  final bytes? => formatFileSize(bytes),
                  null => 'Fichier PDF',
                }, style: text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          BristolIconButton(
            icon: PhosphorIconsRegular.x,
            tooltip: 'Retirer le PDF',
            background: context.colors.surfaceMuted,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final radius = BorderRadius.circular(AppRadius.md);

    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLength: 40,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      style: text.bodyLarge,
      cursorColor: c.textPrimary,
      decoration: InputDecoration(
        hintText: 'Ex. Photosynthèse',
        hintStyle: text.bodyLarge?.copyWith(color: c.textSecondary),
        counterText: '', // on cache le compteur « 0/40 »
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c.textPrimary, width: 2),
        ),
      ),
    );
  }
}

/// Le nombre de cartes : − / gros chiffre / +, par pas de [step].
class _CardCountStepper extends StatelessWidget {
  const _CardCountStepper({
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;

    return BristolCard(
      radius: AppRadius.lg,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          BristolIconButton(
            icon: PhosphorIconsRegular.minus,
            tooltip: 'Moins de cartes',
            background: c.surfaceMuted,
            onPressed: value > min ? () => onChanged(value - step) : null,
          ),
          Expanded(
            // Le lecteur d'écran annonce « 15 cartes » à chaque changement.
            child: Semantics(
              liveRegion: true,
              label: '$value cartes',
              child: ExcludeSemantics(
                child: Column(
                  children: [
                    AnimatedSwitcher(
                      duration: AppMotion.short,
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: animation,
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                      child: Text(
                        '$value',
                        key: ValueKey(value),
                        style: text.displaySmall,
                      ),
                    ),
                    Text('cartes', style: text.bodySmall),
                  ],
                ),
              ),
            ),
          ),
          BristolIconButton(
            icon: PhosphorIconsRegular.plus,
            tooltip: 'Plus de cartes',
            background: c.surfaceMuted,
            onPressed: value < max ? () => onChanged(value + step) : null,
          ),
        ],
      ),
    );
  }
}
