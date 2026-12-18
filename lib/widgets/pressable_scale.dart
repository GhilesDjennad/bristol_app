import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_dimens.dart';

/// Rend n'importe quel widget « appuyable » : il rétrécit légèrement sous
/// le doigt et vibre brièvement au tap. Remplace l'effet d'encre de
/// Material, qui fait « app Flutter par défaut ».
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    required this.onPressed,
    this.scale = 0.96,
    this.haptic = true,
    this.semanticLabel,
  });

  final Widget child;

  /// `null` = désactivé : le widget devient semi-transparent.
  final VoidCallback? onPressed;

  /// Taille pendant l'appui (0.96 = 96 %).
  final double scale;

  final bool haptic;

  /// Texte lu par le lecteur d'écran, si l'enfant n'en contient pas.
  final String? semanticLabel;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _handleTap() {
    if (widget.haptic) HapticFeedback.lightImpact();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        label: widget.semanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          onTap: enabled ? _handleTap : null,
          child: AnimatedScale(
            scale: _pressed ? widget.scale : 1,
            duration: AppMotion.press,
            curve: Curves.easeOut,
            child: AnimatedOpacity(
              opacity: enabled ? 1 : 0.4,
              duration: AppMotion.short,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
