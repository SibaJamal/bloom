import 'package:isar/isar.dart';

import 'package:bloom/domain/plants/i_plant_repository.dart';
import 'package:bloom/domain/plants/plant.dart';

/// Isar-backed implementation of [IPlantRepository].
///
/// This is the only class in the codebase that knows the data is stored in
/// Isar. Everything above it depends on the [IPlantRepository] facade.
class IsarPlantRepository implements IPlantRepository {
  IsarPlantRepository(this._isar);

  final Isar _isar;

  IsarCollection<Plant> get _plants => _isar.plants;

  @override
  Stream<List<Plant>> watchAll() {
    // `fireImmediately` pushes the current data on subscription so the UI has
    // something to render right away, then re-emits on every change.
    return _plants
        .where()
        .sortByCreatedAtDesc()
        .watch(fireImmediately: true);
  }

  @override
  Future<List<Plant>> getAll() {
    return _plants.where().sortByCreatedAtDesc().findAll();
  }

  @override
  Future<Plant?> getById(int id) {
    return _plants.get(id);
  }

  @override
  Future<Plant> save(Plant plant) async {
    await _isar.writeTxn(() async {
      // put() assigns the auto-increment id and mutates `plant.id` in place.
      await _plants.put(plant);
    });
    return plant;
  }

  @override
  Future<void> delete(int id) async {
    await _isar.writeTxn(() async {
      await _plants.delete(id);
    });
  }
}
