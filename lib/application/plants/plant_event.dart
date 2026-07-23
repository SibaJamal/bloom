part of 'plant_bloc.dart';

/// Base type for all events handled by [PlantBloc].
sealed class PlantEvent {
  const PlantEvent();
}

/// Starts listening to the repository's reactive stream of plants.
/// Dispatch this once when the screen is first shown.
class PlantsSubscriptionRequested extends PlantEvent {
  const PlantsSubscriptionRequested();
}

/// Internal event emitted whenever the repository stream pushes new data.
class _PlantsUpdated extends PlantEvent {
  const _PlantsUpdated(this.plants);

  final List<Plant> plants;
}

/// Creates a new plant and schedules its first watering reminder.
class PlantAdded extends PlantEvent {
  const PlantAdded({
    required this.name,
    this.species,
    this.notes,
    this.wateringIntervalDays = 7,
    this.avatarIndex = 0,
    this.photoPath,
    this.lastWateredAt,
  });

  final String name;
  final String? species;
  final String? notes;
  final int wateringIntervalDays;
  final int avatarIndex;

  /// Absolute path to a user-supplied photo, or null to use [avatarIndex].
  final String? photoPath;

  /// When the plant was last watered before being added (drives the first
  /// reminder). Defaults to "now" when null.
  final DateTime? lastWateredAt;
}

/// Persists edits to an existing plant's profile and reschedules its reminder.
class PlantUpdated extends PlantEvent {
  const PlantUpdated({
    required this.plant,
    required this.name,
    this.species,
    this.notes,
    required this.wateringIntervalDays,
    required this.avatarIndex,
    this.photoPath,
  });

  final Plant plant;
  final String name;
  final String? species;
  final String? notes;
  final int wateringIntervalDays;
  final int avatarIndex;

  /// New photo path, or null to fall back to [avatarIndex]. Set explicitly on
  /// the saved plant so switching from a photo back to an avatar clears it.
  final String? photoPath;
}

/// Marks a plant as watered now and reschedules its next reminder.
class PlantWatered extends PlantEvent {
  const PlantWatered(this.plant);

  final Plant plant;
}

/// Deletes a plant and cancels its pending reminder.
class PlantDeleted extends PlantEvent {
  const PlantDeleted(this.plant);

  final Plant plant;
}
