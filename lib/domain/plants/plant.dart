import 'package:isar/isar.dart';

// Run `dart run build_runner build` (or `--delete-conflicting-outputs`)
// to generate this part file.
part 'plant.g.dart';

/// A plant tracked by the user. This is the core domain entity and is also the
/// Isar persistence model (annotated with `@collection`).
///
/// Keeping the Isar annotations on the domain entity is a deliberate trade-off
/// for an offline-first app: it avoids an extra mapping layer while the schema
/// stays small. If the persistence and domain shapes ever diverge, split this
/// into a separate DTO under `infrastructure/`.
@collection
class Plant {
  Plant({
    this.id = Isar.autoIncrement,
    required this.name,
    this.species,
    this.notes,
    this.wateringIntervalDays = 7,
    this.lastWateredAt,
    this.nextReminderAt,
    this.avatarIndex = 0,
    this.photoPath,
  });

  /// Isar primary key. `Isar.autoIncrement` lets Isar assign the id on insert.
  Id id;

  /// Human-readable name, indexed for fast lookup/sorting.
  @Index(caseSensitive: false)
  String name;

  String? species;

  String? notes;

  /// How often (in days) the plant should be watered. Drives reminders.
  int wateringIntervalDays;

  /// Creation timestamp. Kept out of the constructor (defaulted here) because
  /// Isar requires constructor parameter types to match property types exactly;
  /// Isar assigns the stored value via the setter when deserializing.
  DateTime createdAt = DateTime.now();

  DateTime? lastWateredAt;

  /// The next scheduled watering reminder, if any. Stored so the UI can render
  /// upcoming reminders without querying the OS notification center.
  DateTime? nextReminderAt;

  /// Which built-in botanical avatar represents this plant. Keeps the plant's
  /// visual identity consistent everywhere it appears (Today, Garden, Profile).
  /// Used as the visual identity whenever [photoPath] is null.
  int avatarIndex;

  /// Absolute path to a user-supplied photo (copied into the app's documents
  /// directory) that overrides [avatarIndex] as the plant's picture. Null when
  /// the user prefers one of the built-in avatars.
  String? photoPath;

  /// How many notification slots are reserved per plant: one for the due-date
  /// reminder plus a few daily "still thirsty" nags queued after it. Kept small
  /// on purpose — iOS caps the number of *pending* notifications at 64, so the
  /// pre-queued window has to stay modest across all plants. The launch-time
  /// reconciliation re-arms plants whenever the app opens, so a short window is
  /// enough in practice.
  static const int reminderSlots = 3;

  /// Base notification id for this plant. Derived from [id] with a reserved
  /// block of [reminderSlots] contiguous ids so different plants never collide.
  /// Masked into the positive 32-bit range the Android plugin requires.
  ///
  /// Ignored by Isar because it is fully computed from persisted state.
  @ignore
  int get baseNotificationId => (id * reminderSlots) & 0x7fffffff;

  /// Notification id for the reminder at [offset] days past the due date
  /// (offset `0` is the due-date reminder itself; `1..` are the daily nags).
  /// Methods aren't persisted by Isar, so no `@ignore` is needed here.
  int notificationIdForOffset(int offset) =>
      (baseNotificationId + offset) & 0x7fffffff;

  Plant copyWith({
    Id? id,
    String? name,
    String? species,
    String? notes,
    int? wateringIntervalDays,
    DateTime? createdAt,
    DateTime? lastWateredAt,
    DateTime? nextReminderAt,
    int? avatarIndex,
    String? photoPath,
  }) {
    return Plant(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      notes: notes ?? this.notes,
      wateringIntervalDays: wateringIntervalDays ?? this.wateringIntervalDays,
      lastWateredAt: lastWateredAt ?? this.lastWateredAt,
      nextReminderAt: nextReminderAt ?? this.nextReminderAt,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      photoPath: photoPath ?? this.photoPath,
    )..createdAt = createdAt ?? this.createdAt;
  }
}
