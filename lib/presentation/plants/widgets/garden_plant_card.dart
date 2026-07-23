import 'package:flutter/material.dart';

import 'package:bloom/domain/plants/plant.dart';
import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';
import 'package:bloom/presentation/plants/plant_status.dart';
import 'package:bloom/presentation/plants/widgets/plant_avatar.dart';

/// A plant card on the My Garden screen. Its appearance is driven entirely by
/// the derived [WateringState], mapping to the four designs:
///
/// * [WateringState.dueToday]     → ORANGE, with a "Water Now" action.
/// * [WateringState.wateredToday] → BLUE, calm, no action.
/// * [WateringState.overdue]      → RED, urgent, with a "Water Now" action.
/// * [WateringState.notDue]       → WHITE, resting, no action.
class GardenPlantCard extends StatelessWidget {
  const GardenPlantCard({
    super.key,
    required this.plant,
    required this.onTap,
    required this.onWater,
    this.now,
  });

  final Plant plant;
  final VoidCallback onTap;
  final VoidCallback onWater;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = plant.wateringState(now);
    final style = _GardenCardStyle.of(state);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: BorderRadius.circular(BloomRadius.lg),
          border: style.borderColor == null
              ? null
              : Border.all(color: style.borderColor!, width: 2),
          boxShadow: [
            BoxShadow(
              color: BloomPalette.primary.withValues(alpha: 0.05),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: style.titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        plant.statusLabel(now),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: style.statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                PlantAvatar(
                  avatarIndex: plant.avatarIndex,
                  photoPath: plant.photoPath,
                  size: 64,
                ),
              ],
            ),
            const SizedBox(height: 20),
            _InfoRow(
              icon: Icons.water_drop_rounded,
              iconColor: style.iconColor,
              text: plant.frequencyLabel,
              textColor: style.bodyColor,
            ),
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.calendar_today_rounded,
              iconColor: style.iconColor,
              text: plant.lastWateredLabel(now),
              textColor: style.emphasizeLastWatered
                  ? BloomPalette.error
                  : style.bodyColor,
              bold: style.emphasizeLastWatered,
            ),
            if (style.showWaterButton) ...[
              const SizedBox(height: 20),
              _WaterNowButton(
                onWater: onWater,
                background: style.waterButtonBg!,
                foreground: style.waterButtonFg!,
                elevated: state == WateringState.overdue,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
    this.bold = false,
  });

  final IconData icon;
  final Color iconColor;
  final String text;
  final Color textColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: textColor,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _WaterNowButton extends StatelessWidget {
  const _WaterNowButton({
    required this.onWater,
    required this.background,
    required this.foreground,
    required this.elevated,
  });

  final VoidCallback onWater;
  final Color background;
  final Color foreground;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onWater,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(BloomRadius.full),
          boxShadow: elevated
              ? [
                  BoxShadow(
                    color: background.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.opacity_rounded, size: 18, color: foreground),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Water Now',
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

/// Resolves the color tokens for a given [WateringState].
class _GardenCardStyle {
  const _GardenCardStyle({
    required this.background,
    required this.titleColor,
    required this.statusColor,
    required this.bodyColor,
    required this.iconColor,
    this.borderColor,
    this.showWaterButton = false,
    this.waterButtonBg,
    this.waterButtonFg,
    this.emphasizeLastWatered = false,
  });

  final Color background;
  final Color titleColor;
  final Color statusColor;
  final Color bodyColor;
  final Color iconColor;
  final Color? borderColor;
  final bool showWaterButton;
  final Color? waterButtonBg;
  final Color? waterButtonFg;
  final bool emphasizeLastWatered;

  factory _GardenCardStyle.of(WateringState state) {
    switch (state) {
      case WateringState.dueToday:
        return const _GardenCardStyle(
          background: BloomPalette.secondaryFixed,
          titleColor: BloomPalette.onSurface,
          statusColor: BloomPalette.onSecondaryFixedVariant,
          bodyColor: BloomPalette.onSurfaceVariant,
          iconColor: BloomPalette.secondary,
          showWaterButton: true,
          waterButtonBg: BloomPalette.secondaryContainer,
          waterButtonFg: BloomPalette.onSecondaryContainer,
        );
      case WateringState.overdue:
        return _GardenCardStyle(
          background: BloomPalette.errorContainer.withValues(alpha: 0.4),
          titleColor: BloomPalette.onSurface,
          statusColor: BloomPalette.error,
          bodyColor: BloomPalette.onSurfaceVariant,
          iconColor: BloomPalette.error,
          borderColor: BloomPalette.error.withValues(alpha: 0.2),
          showWaterButton: true,
          waterButtonBg: BloomPalette.error,
          waterButtonFg: BloomPalette.onError,
          emphasizeLastWatered: true,
        );
      case WateringState.wateredToday:
        return const _GardenCardStyle(
          background: BloomPalette.tertiaryFixed,
          titleColor: BloomPalette.onTertiaryContainer,
          statusColor: BloomPalette.onTertiaryFixedVariant,
          bodyColor: BloomPalette.onTertiaryContainer,
          iconColor: BloomPalette.tertiary,
        );
      case WateringState.notDue:
        return const _GardenCardStyle(
          background: BloomPalette.surfaceContainerLowest,
          titleColor: BloomPalette.onSurface,
          statusColor: BloomPalette.primary,
          bodyColor: BloomPalette.onSurfaceVariant,
          iconColor: BloomPalette.secondary,
        );
    }
  }
}
