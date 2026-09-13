import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../data/sample_flashcards.dart';
import '../theme/app_text_styles.dart';
import 'review_screen.dart';

class ImportScreen extends StatelessWidget {
  const ImportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(
                PhosphorIconsRegular.cardsThree,
                size: 64,
                color: colors.primary,
              ),
              const SizedBox(height: 16),
              Text(
                "Bristol",
                style: AppTextStyles.screenTitle(colors.onSurface),
              ),
              const SizedBox(height: 8),
              Text(
                "Transforme tes cours en flashcards",
                textAlign: TextAlign.center,
                style: AppTextStyles.body(
                  colors.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 32),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 24,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const ReviewScreen(flashcards: sampleFlashcards),
                    ),
                  );
                },
                child: Text(
                  "Commencer la révision",
                  style: AppTextStyles.buttonLabel(colors.onPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
