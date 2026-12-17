import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../providers/theme_provider.dart';
import 'bristol_segmented_control.dart';

/// Choix du thème : clair, sombre, ou celui du téléphone (« Système »).
class ThemeModeSelector extends ConsumerWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);

    return BristolSegmentedControl<ThemeMode>(
      selected: mode,
      onChanged: (value) => ref.read(themeModeProvider.notifier).setMode(value),
      segments: [
        BristolSegment(
          value: ThemeMode.light,
          label: 'Clair',
          icon: PhosphorIconsRegular.sun,
        ),
        BristolSegment(
          value: ThemeMode.dark,
          label: 'Sombre',
          icon: PhosphorIconsRegular.moon,
        ),
        BristolSegment(
          value: ThemeMode.system,
          label: 'Système',
          icon: PhosphorIconsRegular.circleHalf,
        ),
      ],
    );
  }
}
