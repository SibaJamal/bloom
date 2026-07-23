import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'package:bloom/domain/plants/plant.dart';

/// Owns the single Isar instance for the app.
///
/// Isar recommends one open instance per isolate; this provider centralizes
/// opening it (registering all collection schemas) so the rest of the
/// infrastructure layer can depend on a ready-to-use [Isar] handle.
class IsarProvider {
  IsarProvider._();

  static Isar? _instance;

  /// Returns the already-open instance, or throws if [open] was not awaited
  /// first. Use this from repositories after startup has completed.
  static Isar get instance {
    final isar = _instance;
    if (isar == null) {
      throw StateError(
        'Isar has not been opened yet. Call IsarProvider.open() during app '
        'startup before accessing IsarProvider.instance.',
      );
    }
    return isar;
  }

  /// Opens Isar in the application documents directory and registers every
  /// collection schema. Idempotent: returns the existing instance if already
  /// open (e.g. after a hot restart).
  static Future<Isar> open() async {
    if (_instance != null && _instance!.isOpen) {
      return _instance!;
    }

    final existing = Isar.getInstance();
    if (existing != null) {
      _instance = existing;
      return existing;
    }

    final dir = await getApplicationDocumentsDirectory();
    _instance = await Isar.open(
      [PlantSchema],
      directory: dir.path,
    );
    return _instance!;
  }
}
