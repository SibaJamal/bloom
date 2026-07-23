import 'package:flutter/material.dart';

import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/plants/widgets/bloom_button.dart';

/// A centered empty-state block used to replace only the *middle* section of a
/// page (the header, calendar strip and bottom nav stay put). Shared by the
/// "Today" and "My Garden" empty designs.
class BloomEmptyState extends StatelessWidget {
  const BloomEmptyState({
    super.key,
    this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData? icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 72, color: BloomPalette.primary),
              const SizedBox(height: 28),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: BloomPalette.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: BloomPalette.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 28),
              BloomButton(
                label: actionLabel!,
                icon: Icons.eco_rounded,
                expand: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
