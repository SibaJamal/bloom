import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Persists user-supplied plant photos into the app's documents directory.
///
/// `image_picker` returns files in a temporary/cache location that the OS can
/// purge at any time, so we copy the picked image into a stable, app-owned
/// folder and store *that* path on the plant. This keeps photos available for
/// the life of the plant and lets us clean them up when they change or the
/// plant is removed.
class PlantPhotoStorage {
  static const _folderName = 'plant_photos';

  Future<Directory> _photosDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, _folderName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copies the image at [sourcePath] into the app's photo folder and returns
  /// the new absolute path. Each save gets a unique filename so replacing a
  /// photo never collides with a cached one.
  Future<String> save(String sourcePath) async {
    final dir = await _photosDir();
    final extension = p.extension(sourcePath).isEmpty
        ? '.jpg'
        : p.extension(sourcePath);
    final fileName = '${DateTime.now().microsecondsSinceEpoch}$extension';
    final destination = p.join(dir.path, fileName);
    await File(sourcePath).copy(destination);
    return destination;
  }

  /// Deletes the file at [path] if it exists. Safe to call with a null path or
  /// an already-missing file (both are no-ops).
  Future<void> delete(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
