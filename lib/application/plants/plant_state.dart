part of 'plant_bloc.dart';

enum PlantStatus { initial, loading, success, failure }

/// Immutable UI state for the plants feature.
class PlantState {
  const PlantState({
    this.status = PlantStatus.initial,
    this.plants = const <Plant>[],
    this.errorMessage,
  });

  final PlantStatus status;
  final List<Plant> plants;
  final String? errorMessage;

  PlantState copyWith({
    PlantStatus? status,
    List<Plant>? plants,
    String? errorMessage,
  }) {
    return PlantState(
      status: status ?? this.status,
      plants: plants ?? this.plants,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
