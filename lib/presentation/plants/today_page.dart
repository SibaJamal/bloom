import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:bloom/application/plants/plant_bloc.dart';
import 'package:bloom/domain/plants/plant.dart';
import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';
import 'package:bloom/presentation/plants/plant_status.dart';
import 'package:bloom/presentation/plants/plant_profile_page.dart';
import 'package:bloom/presentation/plants/widgets/bloom_empty_state.dart';
import 'package:bloom/presentation/plants/widgets/notification_permission_banner.dart';
import 'package:bloom/presentation/plants/widgets/today_task_card.dart';
import 'package:bloom/presentation/plants/widgets/weekly_calendar_strip.dart';

/// "Today's Watering" — the daily care dashboard. Shows the weekly calendar
/// strip plus the plants that need watering today (and those already watered).
class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.onAddPlant});

  final VoidCallback onAddPlant;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return BlocBuilder<PlantBloc, PlantState>(
      builder: (context, state) {
        final plants = state.plants;

        // Plants still needing water today (overdue first, then due today).
        final todo = plants.where((p) => p.needsWater(now)).toList()
          ..sort((a, b) => a.daysUntilDue(now).compareTo(b.daysUntilDue(now)));
        // Plants already watered today — shown as satisfied cards.
        final watered = plants.where((p) => p.wasWateredOn(now)).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BloomSpacing.safeMargin,
                BloomSpacing.base,
                BloomSpacing.safeMargin,
                BloomSpacing.gutter,
              ),
              child: Column(
                children: [
                  const NotificationPermissionBanner(),
                  WeeklyCalendarStrip(
                    taskDays: _taskDays(plants, now),
                    now: now,
                  ),
                ],
              ),
            ),
            Expanded(
              child: plants.isEmpty
                  ? _sleepingEmptyState()
                  : _CareList(todo: todo, watered: watered, now: now),
            ),
          ],
        );
      },
    );
  }

  Widget _sleepingEmptyState() {
    return Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BloomSpacing.safeMargin,
        ),
        child: BloomEmptyState(
          title: 'Your garden is\nsleeping',
          message:
              'Add your first plant to start receiving watering reminders and care tips.',
          actionLabel: 'Add Your First Plant',
          onAction: onAddPlant,
        ),
      ),
    );
  }

  /// Calendar days that carry a watering task. Every plant contributes its next
  /// scheduled watering day (including plants watered today, whose next day is
  /// in the future); overdue plants additionally flag *today* since they still
  /// need action now. The strip only highlights the ones that fall in its
  /// visible window.
  Set<DateTime> _taskDays(List<Plant> plants, DateTime now) {
    final today = dateOnly(now);
    final days = <DateTime>{};
    for (final plant in plants) {
      final due = plant.nextDueDate ?? today;
      days.add(due);
      if (due.isBefore(today)) days.add(today);
    }
    return days;
  }
}

class _CareList extends StatelessWidget {
  const _CareList({
    required this.todo,
    required this.watered,
    required this.now,
  });

  final List<Plant> todo;
  final List<Plant> watered;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tasksLeft = todo.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        BloomSpacing.safeMargin,
        BloomSpacing.base,
        BloomSpacing.safeMargin,
        BloomSpacing.sectionGap,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                "Today's Care",
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: BloomPalette.primary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: BloomPalette.surfaceContainer,
                borderRadius: BorderRadius.circular(BloomRadius.full),
              ),
              child: Text(
                tasksLeft == 0
                    ? 'All done'
                    : '$tasksLeft ${tasksLeft == 1 ? 'task' : 'tasks'} left',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: BloomPalette.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: BloomSpacing.gutter),
        if (todo.isEmpty && watered.isEmpty)
          _AllCaughtUp()
        else ...[
          for (final plant in todo)
            Padding(
              padding: const EdgeInsets.only(bottom: BloomSpacing.gutter),
              child: TodayTaskCard(
                plant: plant,
                state: plant.wateringState(now),
                now: now,
                onWater: () =>
                    context.read<PlantBloc>().add(PlantWatered(plant)),
                onTap: () => PlantProfilePage.push(context, plant),
              ),
            ),
          for (final plant in watered)
            Padding(
              padding: const EdgeInsets.only(bottom: BloomSpacing.gutter),
              child: TodayTaskCard(
                plant: plant,
                state: WateringState.wateredToday,
                now: now,
                onWater: () {},
                onTap: () => PlantProfilePage.push(context, plant),
              ),
            ),
        ],
      ],
    );
  }
}

class _AllCaughtUp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(
            Icons.wb_sunny_rounded,
            size: 56,
            color: BloomPalette.primaryContainer,
          ),
          const SizedBox(height: 16),
          Text(
            "You're all caught up!",
            style: theme.textTheme.titleLarge?.copyWith(
              color: BloomPalette.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'No plants need watering today. Enjoy your garden.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: BloomPalette.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
