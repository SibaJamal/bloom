import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:bloom/application/plants/plant_bloc.dart';
import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';
import 'package:bloom/presentation/plants/plant_profile_page.dart';
import 'package:bloom/presentation/plants/widgets/add_plant_card.dart';
import 'package:bloom/presentation/plants/widgets/bloom_empty_state.dart';
import 'package:bloom/presentation/plants/widgets/garden_plant_card.dart';

/// "My Garden" — the full collection of the user's plants. Each card reflects
/// the plant's watering state; an empty garden shows the waiting empty state.
class MyGardenPage extends StatelessWidget {
  const MyGardenPage({super.key, required this.onAddPlant});

  final VoidCallback onAddPlant;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlantBloc, PlantState>(
      builder: (context, state) {
        final plants = state.plants;
        final isEmpty = plants.isEmpty;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            BloomSpacing.safeMargin,
            BloomSpacing.gutter,
            BloomSpacing.safeMargin,
            BloomSpacing.sectionGap,
          ),
          children: [
            _Header(count: plants.length, isEmpty: isEmpty),
            const SizedBox(height: BloomSpacing.sectionGap),
            if (isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: BloomEmptyState(
                  icon: Icons.eco_rounded,
                  title: 'Your Garden is Waiting',
                  message:
                      'Start your botanical journey by adding your first plant buddy.',
                  actionLabel: 'Add Your First Plant',
                  onAction: onAddPlant,
                ),
              )
            else ...[
              for (final plant in plants)
                Padding(
                  padding: const EdgeInsets.only(bottom: BloomSpacing.gutter),
                  child: GardenPlantCard(
                    plant: plant,
                    onTap: () => PlantProfilePage.push(context, plant),
                    onWater: () =>
                        context.read<PlantBloc>().add(PlantWatered(plant)),
                  ),
                ),
              AddPlantCard(onTap: onAddPlant),
            ],
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.count, required this.isEmpty});

  final int count;
  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MY COLLECTION',
          style: theme.textTheme.labelLarge?.copyWith(
            color: BloomPalette.primary,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Your Beautiful Garden',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          isEmpty
              ? "Your garden is currently empty, but it's full of potential!"
              : "You're doing a great job! Your $count plant "
                    "${count == 1 ? 'buddy is' : 'buddies are'} thriving under your care.",
          style: theme.textTheme.bodyMedium?.copyWith(
            color: BloomPalette.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
