import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../providers/courses_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/bristol_button.dart';
import 'component_gallery_screen.dart';

const _pagePadding = 24.0;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final hardColor = isDark
        ? AppColors.ratingHardDark
        : AppColors.ratingHardLight;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Paramètres"),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(_pagePadding, 16, _pagePadding, 24),
        children: [
          Text(
            "Apparence",
            style: AppTextStyles.caption(
              colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          _themeToggle(ref, themeMode, colors, border),
          const SizedBox(height: 32),
          Text(
            "Données",
            style: AppTextStyles.caption(
              colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _confirmReset(context, ref),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  PhosphorIcon(
                    PhosphorIconsRegular.trash,
                    color: hardColor,
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Réinitialiser toutes les données",
                      style: AppTextStyles.body(colors.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          if (kDebugMode) ...[
            BristolButton(
              label: "Galerie des composants",
              icon: PhosphorIconsRegular.sparkle,
              variant: BristolButtonVariant.neutral,
              expand: true,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ComponentGalleryScreen(),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
          Text(
            "À propos",
            style: AppTextStyles.caption(
              colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                PhosphorIcon(
                  PhosphorIconsRegular.info,
                  color: colors.onSurface.withValues(alpha: 0.5),
                  size: 18,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Bristol",
                    style: AppTextStyles.body(colors.onSurface),
                  ),
                ),
                Text(
                  "v0.1.0",
                  style: AppTextStyles.caption(
                    colors.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeToggle(
    WidgetRef ref,
    ThemeMode current,
    ColorScheme colors,
    Color border,
  ) {
    final modes = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];
    final labels = ["Clair", "Sombre", "Système"];
    final icons = [
      PhosphorIconsRegular.sun,
      PhosphorIconsRegular.moon,
      PhosphorIconsRegular.circleHalf,
    ];

    return Row(
      children: List.generate(modes.length, (index) {
        final isSelected = current == modes[index];
        final fg = isSelected ? colors.onPrimary : colors.onSurface;
        return Expanded(
          child: GestureDetector(
            onTap: () =>
                ref.read(themeModeProvider.notifier).setMode(modes[index]),
            child: Container(
              margin: EdgeInsets.only(left: index == 0 ? 0 : 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? colors.primary : colors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isSelected ? colors.primary : border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PhosphorIcon(icons[index], color: fg, size: 20),
                  const SizedBox(height: 6),
                  Text(labels[index], style: AppTextStyles.caption(fg)),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  void _confirmReset(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hardColor = isDark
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
                  "Réinitialiser les données ?",
                  style: AppTextStyles.sectionTitle(colors.onSurface),
                ),
                const SizedBox(height: 8),
                Text(
                  "Tous tes cours et ton historique seront définitivement supprimés.",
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
                      ref.read(coursesProvider.notifier).reset();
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
