import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/flashcard.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/theme_context.dart';
import 'bristol_card.dart';

/// Une flashcard repliée sur sa question ; un appui déplie la réponse.
///
/// À gauche, une pastille : un rond citron ✓ ou corail ✗ si on donne
/// [knew] (résultats d'une session), sinon le [number] de la carte.
class FlashcardTile extends StatefulWidget {
  const FlashcardTile({super.key, required this.card, this.knew, this.number});

  final Flashcard card;
  final bool? knew;
  final int? number;

  @override
  State<FlashcardTile> createState() => _FlashcardTileState();
}

class _FlashcardTileState extends State<FlashcardTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: BristolCard(
        onPressed: () => setState(() => _expanded = !_expanded),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Badge(knew: widget.knew, number: widget.number),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(widget.card.question, style: text.titleSmall),
                ),
                const SizedBox(width: AppSpacing.sm),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: AppMotion.short,
                  child: Icon(
                    PhosphorIconsRegular.caretDown,
                    size: 18,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
            // AnimatedSize : la carte s'agrandit en douceur pour montrer
            // la réponse, au lieu de sauter.
            AnimatedSize(
              duration: AppMotion.short,
              curve: AppMotion.standard,
              alignment: Alignment.topCenter,
              child: _expanded
                  ? Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.md,
                        left: 40,
                      ),
                      child: Text(
                        widget.card.answer,
                        style: text.bodyMedium?.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.knew, required this.number});

  final bool? knew;
  final int? number;

  @override
  Widget build(BuildContext context) {
    final knew = this.knew;

    if (knew == null) {
      return Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.colors.surfaceMuted,
          shape: BoxShape.circle,
        ),
        child: Text('${number ?? ''}', style: context.text.labelSmall),
      );
    }

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: knew ? BristolPalette.lime : BristolPalette.coral,
        shape: BoxShape.circle,
      ),
      child: Icon(
        knew ? PhosphorIconsRegular.check : PhosphorIconsRegular.x,
        size: 16,
        color: BristolPalette.ink,
      ),
    );
  }
}
