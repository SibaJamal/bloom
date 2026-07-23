import 'package:bloom/domain/plants/plant.dart';

/// Facade describing everything the application layer needs to persist and read
/// [Plant]s. The domain layer depends only on this abstraction; the concrete
/// Isar implementation lives in `infrastructure/`.
///
/// Keeping this interface in the domain layer is what makes the app testable
/// (swap in a fake repository) and storage-agnostic (Isar could be replaced
/// without touching blocs or UI).
abstract class IPlantRepository {
  /// Emits the full list of plants and re-emits whenever the data changes.
  /// Backed by Isar's reactive queries so the UI stays in sync offline.
  Stream<List<Plant>> watchAll();

  Future<List<Plant>> getAll();

  Future<Plant?> getById(int id);

  /// Inserts or updates [plant] and returns the persisted entity (with its
  /// assigned id populated on insert).
  Future<Plant> save(Plant plant);

  Future<void> delete(int id);
}
