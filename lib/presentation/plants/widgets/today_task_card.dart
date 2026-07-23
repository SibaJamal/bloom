import 'package:flutter/material.dart';

import 'package:bloom/domain/plants/plant.dart';
import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';
import 'package:bloom/presentation/plants/plant_status.dart';
import 'package:bloom/presentation/plants/widgets/plant_avatar.dart';

/// A single watering task on the Today screen. Has three states, driven by the
/// plant's derived [WateringState]:
/// * **due today** → orange "Mark as Watered" call-to-action.
/// * **overdue** → same call-to-action but red, signalling urgency (matches the
///   red card in My Garden).
/// * **watered today** → green, satisfied "Watered" state.
///
/// Each card also shows the last-watered date under the name, in the same
/// format (and with the same icon) as the My Garden cards.
///
/// Tapping the card opens the plant profile; tapping the action waters it.
class TodayTaskCard extends StatelessWidget {
  const TodayTaskCard({
    super.key,
    required this.plant,
    required this.state,
    required this.onWater,
    required this.onTap,
    this.now,
  });

  final Plant plant;
  final WateringState state;
  final VoidCallback onWater;
  final VoidCallback onTap;
  final DateTime? now;

  bool get _isOverdue => state == WateringState.overdue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: BloomPalette.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(BloomRadius.lg),
          border: Border.all(
            color: BloomPalette.outlineVariant.withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            PlantAvatar(
              avatarIndex: plant.avatarIndex,
              photoPath: plant.photoPath,
              size: 72,
              shape: BoxShape.rectangle,
              borderRadius: BloomRadius.defaultR,
            ),
            const SizedBox(width: BloomSpacing.gutter),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  _LastWateredRow(
                    label: plant.lastWateredLabel(now),
                    emphasize: _isOverdue,
                  ),
                  const SizedBox(height: 10),
                  _ActionButton(state: state, onWater: onWater),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Last watered: ..." line, matching the My Garden card format and icon.
class _LastWateredRow extends StatelessWidget {
  const _LastWateredRow({required this.label, required this.emphasize});

  final String label;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final color =
        emphasize ? BloomPalette.error : BloomPalette.onSurfaceVariant;
    return Row(
      children: [
        Icon(Icons.calendar_today_rounded, size: 16, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.state, required this.onWater});

  final WateringState state;
  final VoidCallback onWater;

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case WateringState.overdue:
        return _PillAction(
          onTap: onWater,
          background: BloomPalette.error,
          foreground: BloomPalette.onError,
          icon: Icons.water_drop_rounded,
          label: 'Mark as Watered',
        );
      case WateringState.wateredToday:
        return _PillAction(
          onTap: null,
          background: BloomPalette.primaryFixedDim,
          foreground: BloomPalette.onPrimaryFixedVariant,
          icon: Icons.check_rounded,
          label: 'Watered',
        );
      case WateringState.dueToday:
      case WateringState.notDue:
        return _PillAction(
          onTap: onWater,
          background: BloomPalette.secondaryContainer,
          foreground: BloomPalette.onSecondaryContainer,
          icon: Icons.water_drop_rounded,
          label: 'Mark as Watered',
        );
    }
  }
}

class _PillAction extends StatelessWidget {
  const _PillAction({
    required this.onTap,
    required this.background,
    required this.foreground,
    required this.icon,
    required this.label,
  });

  final VoidCallback? onTap;
  final Color background;
  final Color foreground;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(BloomRadius.full),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: foreground),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
