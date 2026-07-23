import 'package:flutter/material.dart';

import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';

/// A pill-shaped selectable chip used by the frequency and "last watered"
/// selectors on the Add / Edit screens. Selected chips fill with
/// primary-container; unselected chips show a soft outline.
class BloomChoiceChip extends StatelessWidget {
  const BloomChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = selected
        ? BloomPalette.onPrimaryContainer
        : BloomPalette.onSurfaceVariant;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? BloomPalette.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(BloomRadius.full),
          border: Border.all(
            color: selected
                ? BloomPalette.primaryContainer
                : BloomPalette.outlineVariant,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
