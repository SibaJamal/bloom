import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:bloom/application/plants/plant_bloc.dart';
import 'package:bloom/domain/plants/plant.dart';
import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';
import 'package:bloom/presentation/plants/edit_plant_page.dart';
import 'package:bloom/presentation/plants/plant_status.dart';
import 'package:bloom/presentation/plants/widgets/bloom_app_bar.dart';
import 'package:bloom/presentation/plants/widgets/bloom_button.dart';
import 'package:bloom/presentation/plants/widgets/plant_avatar.dart';

/// Detailed profile for a single plant, reachable by tapping any garden card
/// (in any state) or any Today task. Reads the *live* plant from the bloc by
/// id so watering / edits reflect immediately and a delete pops the screen.
class PlantProfilePage extends StatelessWidget {
  const PlantProfilePage({super.key, required this.plantId});

  final int plantId;

  static Future<void> push(BuildContext context, Plant plant) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlantProfilePage(plantId: plant.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: BloomAppBar(
        showBack: true,
        actions: [
          BlocBuilder<PlantBloc, PlantState>(
            builder: (context, state) {
              final plant = _find(state, plantId);
              if (plant == null) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.edit_rounded),
                color: BloomPalette.onSurfaceVariant,
                onPressed: () => EditPlantPage.push(context, plant),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<PlantBloc, PlantState>(
        builder: (context, state) {
          final plant = _find(state, plantId);
          // Plant was deleted while this screen was open — leave gracefully.
          if (plant == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (Navigator.of(context).canPop()) Navigator.of(context).pop();
            });
            return const SizedBox.shrink();
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.safeMargin,
              BloomSpacing.base,
              BloomSpacing.safeMargin,
              BloomSpacing.sectionGap,
            ),
            children: [
              const SizedBox(height: 8),
              Center(child: _Avatar(plant: plant)),
              const SizedBox(height: 24),
              Text(
                plant.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.displayLarge?.copyWith(
                  color: BloomPalette.secondary,
                ),
              ),
              if (plant.species != null && plant.species!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  plant.species!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: BloomPalette.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: BloomSpacing.sectionGap),
              _NextWateringCard(plant: plant),
              if (plant.notes != null && plant.notes!.trim().isNotEmpty) ...[
                const SizedBox(height: BloomSpacing.gutter),
                _NotesCard(notes: plant.notes!.trim()),
              ],
              const SizedBox(height: BloomSpacing.sectionGap),
              BloomButton(
                label: 'Remove from Garden',
                icon: Icons.delete_outline_rounded,
                variant: BloomButtonVariant.destructive,
                onPressed: () => _confirmRemove(context, plant),
              ),
            ],
          );
        },
      ),
    );
  }

  Plant? _find(PlantState state, int id) {
    for (final p in state.plants) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> _confirmRemove(BuildContext context, Plant plant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BloomRadius.md),
        ),
        title: const Text('Remove from Garden?'),
        content: Text(
          '${plant.name} will be removed and its reminders cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: BloomPalette.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<PlantBloc>().add(PlantDeleted(plant));
      // The BlocBuilder will detect the removal and pop automatically.
    }
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.plant});

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: BloomPalette.primary.withValues(alpha: 0.08),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: PlantAvatar(
            avatarIndex: plant.avatarIndex,
            photoPath: plant.photoPath,
            size: 176,
            borderColor: Colors.white,
            borderWidth: 8,
          ),
        ),
        Positioned(
          bottom: 8,
          right: 16,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: _statusColor(plant.wateringState()),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
            ),
          ),
        ),
      ],
    );
  }

  Color _statusColor(WateringState state) {
    switch (state) {
      case WateringState.overdue:
        return BloomPalette.error;
      case WateringState.dueToday:
        return BloomPalette.secondaryContainer;
      case WateringState.wateredToday:
        return BloomPalette.tertiary;
      case WateringState.notDue:
        return BloomPalette.primaryContainer;
    }
  }
}

class _NextWateringCard extends StatelessWidget {
  const _NextWateringCard({required this.plant});

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // When a plant is overdue, the watering indicator turns red to flag it.
    final isOverdue = plant.wateringState() == WateringState.overdue;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: BloomPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BloomRadius.lg),
        border: Border.all(
          color: BloomPalette.surfaceVariant.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isOverdue
                  ? BloomPalette.errorContainer
                  : BloomPalette.tertiaryFixed,
              borderRadius: BorderRadius.circular(BloomRadius.defaultR),
            ),
            child: Icon(
              Icons.water_drop_rounded,
              color: isOverdue ? BloomPalette.error : BloomPalette.tertiary,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NEXT WATERING',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: BloomPalette.onSurfaceVariant,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  plant.nextWateringLabel(),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: isOverdue ? BloomPalette.error : null,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: BloomPalette.surfaceContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.repeat_rounded,
                          size: 16,
                          color: BloomPalette.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          plant.frequencyLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: BloomPalette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: BloomPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BloomRadius.lg),
        border: Border.all(
          color: BloomPalette.surfaceVariant.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.notes_rounded,
                size: 18,
                color: BloomPalette.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                'CARE NOTES',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: BloomPalette.onSurfaceVariant,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '"$notes"',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: BloomPalette.onSurface,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
