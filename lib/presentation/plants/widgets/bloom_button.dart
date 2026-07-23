import 'package:flutter/material.dart';

import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';

/// Visual variants of the one unified action button used across Bloom.
enum BloomButtonVariant {
  /// Solid Cactus-Green primary action (e.g. "Add Your First Plant").
  primary,

  /// Softer primary-container fill (e.g. "Save Changes").
  primaryContainer,

  /// Marigold secondary-container fill (e.g. "Mark as Watered").
  secondary,

  /// Outlined destructive action (e.g. "Remove from Garden").
  destructive,
}

/// The single, reusable "squishy" button for the whole app.
///
/// Per the design system, buttons must feel tactile: they scale down to 0.94
/// on press and gently overshoot (1.03) on release. Extracting this here keeps
/// the "Add Your First Plant" and "Remove from Garden" actions — and every
/// other primary action — pixel-identical everywhere they appear.
class BloomButton extends StatefulWidget {
  const BloomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = BloomButtonVariant.primary,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final BloomButtonVariant variant;

  /// When true (default) the button stretches to the available width.
  final bool expand;

  @override
  State<BloomButton> createState() => _BloomButtonState();
}

class _BloomButtonState extends State<BloomButton>
    with SingleTickerProviderStateMixin {
  double _scale = 1;

  void _setPressed(bool pressed) {
    if (widget.onPressed == null) return;
    setState(() => _scale = pressed ? 0.94 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;

    final (Color bg, Color fg, Border? border, List<BoxShadow> shadow) =
        switch (widget.variant) {
          BloomButtonVariant.primary => (
            BloomPalette.primary,
            BloomPalette.onPrimary,
            null,
            [
              BoxShadow(
                color: BloomPalette.primary.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          BloomButtonVariant.primaryContainer => (
            BloomPalette.primaryContainer,
            BloomPalette.onPrimaryContainer,
            null,
            const <BoxShadow>[],
          ),
          BloomButtonVariant.secondary => (
            BloomPalette.secondaryContainer,
            BloomPalette.onSecondaryContainer,
            null,
            const <BoxShadow>[],
          ),
          BloomButtonVariant.destructive => (
            Colors.transparent,
            BloomPalette.error,
            Border.all(color: BloomPalette.error, width: 2),
            const <BoxShadow>[],
          ),
        };

    final radius = widget.variant == BloomButtonVariant.primary
        ? BloomRadius.lg
        : BloomRadius.full;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutBack,
          child: Container(
            width: widget.expand ? double.infinity : null,
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(radius),
              border: border,
              boxShadow: shadow,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: fg, size: 20),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
