import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class SettingsScreen extends ConsumerWidget {
  final VoidCallback onResetData;

  const SettingsScreen({super.key, required this.onResetData});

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
      appBar: AppBar(title: const Text("Paramètres")),
      body: ListView(
        padding: const EdgeInsets.all(24),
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
            onTap: () => _confirmReset(context),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Bristol", style: AppTextStyles.body(colors.onSurface)),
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

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Réinitialiser les données ?"),
        content: const Text(
          "Tous tes cours et ton historique seront définitivement supprimés.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              onResetData();
              Navigator.pop(context);
            },
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );
  }
}
