import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';
import 'package:bloom/presentation/plants/plant_status.dart';

/// The mini weekly calendar strip on the Today screen.
///
/// Highlights three states per the design:
/// * **Today** — filled green (primary-container).
/// * **Task days** — filled orange (secondary-fixed) for any day that has one
///   or more plants due; there can be several.
/// * **Free days** — no fill, dimmed.
///
/// A small dot under a day indicates it carries at least one watering task.
class WeeklyCalendarStrip extends StatelessWidget {
  const WeeklyCalendarStrip({
    super.key,
    required this.taskDays,
    this.now,
  });

  /// The calendar days (date-only) that have at least one watering task.
  final Set<DateTime> taskDays;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(now ?? DateTime.now());
    // Show 7 days starting one day before today, so upcoming tasks stay visible.
    // Calendar arithmetic keeps every entry at local midnight (DST-safe) so the
    // equality checks against task days below match reliably.
    final start = DateTime(today.year, today.month, today.day - 1);
    final days = List.generate(
      7,
      (i) => DateTime(start.year, start.month, start.day + i),
    );

    return Row(
      children: [
        for (final day in days)
          Expanded(
            child: _DayCell(
              day: day,
              isToday: day == today,
              hasTasks: taskDays.contains(day),
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.hasTasks,
  });

  final DateTime day;
  final bool isToday;
  final bool hasTasks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color background = Colors.transparent;
    Color foreground = BloomPalette.onSurface;
    Color dotColor = Colors.transparent;
    double opacity = 1;

    if (isToday) {
      background = BloomPalette.primaryContainer;
      foreground = BloomPalette.onPrimaryContainer;
      dotColor = hasTasks ? BloomPalette.onPrimaryContainer : Colors.transparent;
    } else if (hasTasks) {
      background = BloomPalette.secondaryFixed;
      foreground = BloomPalette.onSecondaryFixedVariant;
      dotColor = BloomPalette.secondaryContainer;
    } else {
      opacity = 0.5;
    }

    return Opacity(
      opacity: opacity,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(BloomRadius.defaultR),
        ),
        child: Column(
          children: [
            Text(
              DateFormat('EEE').format(day),
              style: theme.textTheme.labelSmall?.copyWith(color: foreground),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('d').format(day),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
