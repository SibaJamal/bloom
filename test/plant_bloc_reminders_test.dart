import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';

import 'package:bloom/application/plants/plant_bloc.dart';
import 'package:bloom/domain/notifications/i_notification_service.dart';
import 'package:bloom/domain/plants/i_plant_repository.dart';
import 'package:bloom/domain/plants/plant.dart';

/// Records every scheduling call so tests can assert on the reminder series.
class RecordingNotificationService implements INotificationService {
  final List<int> scheduled = [];
  final List<DateTime> scheduledDates = [];
  final List<int> cancelled = [];
  int cancelAllCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> areNotificationsEnabled() async => true;

  @override
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    scheduled.add(id);
    scheduledDates.add(scheduledDate);
  }

  @override
  Future<void> cancelReminder(int id) async => cancelled.add(id);

  @override
  Future<void> cancelAll() async => cancelAllCount++;
}

/// Minimal in-memory repository. `watchAll` only emits when [emitStream] is set,
/// so tests that don't care about launch reconciliation stay deterministic.
class InMemoryPlantRepository implements IPlantRepository {
  InMemoryPlantRepository({List<Plant>? seed}) {
    if (seed != null) plants.addAll(seed);
  }

  final List<Plant> plants = [];
  int _nextId = 1;
  bool emitStream = false;

  @override
  Stream<List<Plant>> watchAll() => emitStream
      ? Stream.value(List.of(plants))
      : const Stream<List<Plant>>.empty();

  @override
  Future<List<Plant>> getAll() async => List.of(plants);

  @override
  Future<Plant?> getById(int id) async =>
      plants.where((p) => p.id == id).firstOrNull;

  @override
  Future<Plant> save(Plant plant) async {
    if (plant.id == Isar.autoIncrement) {
      final withId = plant.copyWith(id: _nextId++);
      plants.add(withId);
      return withId;
    }
    final index = plants.indexWhere((p) => p.id == plant.id);
    if (index >= 0) {
      plants[index] = plant;
    } else {
      plants.add(plant);
    }
    return plant;
  }

  @override
  Future<void> delete(int id) async => plants.removeWhere((p) => p.id == id);
}

void main() {
  group('reminder notification id scheme', () {
    test('reserves a contiguous, non-overlapping id block per plant', () {
      final a = Plant(id: 4, name: 'A');
      final b = Plant(id: 5, name: 'B');

      expect(a.baseNotificationId, 4 * Plant.reminderSlots);
      expect(a.notificationIdForOffset(0), a.baseNotificationId);
      expect(a.notificationIdForOffset(2), a.baseNotificationId + 2);

      final aIds = {
        for (var o = 0; o < Plant.reminderSlots; o++) a.notificationIdForOffset(o)
      };
      final bIds = {
        for (var o = 0; o < Plant.reminderSlots; o++) b.notificationIdForOffset(o)
      };
      expect(aIds.intersection(bIds), isEmpty);
    });
  });

  group('PlantBloc reminder scheduling', () {
    test('adding a plant queues the whole series at the reminder hour',
        () async {
      final notifications = RecordingNotificationService();
      final bloc = PlantBloc(
        repository: InMemoryPlantRepository(),
        notificationService: notifications,
      );

      bloc.add(const PlantAdded(name: 'Fern', wateringIntervalDays: 3));
      await pumpEventQueue();

      // Due reminder + one nag per remaining reserved slot, all in the future.
      expect(notifications.scheduled.length, Plant.reminderSlots);
      for (final date in notifications.scheduledDates) {
        expect(date.hour, 9);
        expect(date.isAfter(DateTime.now()), isTrue);
      }
      // Consecutive days, one apart.
      final dates = notifications.scheduledDates;
      for (var i = 1; i < dates.length; i++) {
        expect(dates[i].difference(dates[i - 1]).inDays, 1);
      }

      await bloc.close();
    });

    test('watering cancels the previous series and re-arms a new one',
        () async {
      final notifications = RecordingNotificationService();
      final repo = InMemoryPlantRepository();
      final bloc = PlantBloc(
        repository: repo,
        notificationService: notifications,
      );

      bloc.add(const PlantAdded(name: 'Fern', wateringIntervalDays: 3));
      await pumpEventQueue();
      final saved = repo.plants.single;

      notifications.cancelled.clear();
      notifications.scheduled.clear();

      bloc.add(PlantWatered(saved));
      await pumpEventQueue();

      // Every reserved slot is cancelled, then the future ones re-scheduled.
      expect(notifications.cancelled.length, Plant.reminderSlots);
      expect(notifications.scheduled.length, Plant.reminderSlots);

      await bloc.close();
    });

    test('deleting a plant cancels its entire series', () async {
      final notifications = RecordingNotificationService();
      final repo = InMemoryPlantRepository();
      final bloc = PlantBloc(
        repository: repo,
        notificationService: notifications,
      );

      bloc.add(const PlantAdded(name: 'Fern', wateringIntervalDays: 3));
      await pumpEventQueue();
      final saved = repo.plants.single;

      notifications.cancelled.clear();

      bloc.add(PlantDeleted(saved));
      await pumpEventQueue();

      expect(notifications.cancelled.length, Plant.reminderSlots);
      expect(repo.plants, isEmpty);

      await bloc.close();
    });

    test('reconciles reminders once on first load', () async {
      final notifications = RecordingNotificationService();
      final now = DateTime.now();
      // Persisted plants always carry a nextReminderAt (set on save); mirror
      // that here at the 09:00 reminder hour the bloc uses.
      DateTime dueIn(int days) =>
          DateTime(now.year, now.month, now.day + days, 9);
      final repo = InMemoryPlantRepository(
        seed: [
          Plant(
            id: 1,
            name: 'A',
            wateringIntervalDays: 3,
            lastWateredAt: now,
            nextReminderAt: dueIn(3),
          ),
          Plant(
            id: 2,
            name: 'B',
            wateringIntervalDays: 5,
            lastWateredAt: now,
            nextReminderAt: dueIn(5),
          ),
        ],
      )..emitStream = true;

      final bloc = PlantBloc(
        repository: repo,
        notificationService: notifications,
      )..add(const PlantsSubscriptionRequested());
      await pumpEventQueue();

      // The OS is wiped once, then every plant's future series is re-armed.
      expect(notifications.cancelAllCount, 1);
      expect(notifications.scheduled.length, 2 * Plant.reminderSlots);

      await bloc.close();
    });

    test('reconciliation re-arms an overdue plant with future nags', () async {
      final notifications = RecordingNotificationService();
      final now = DateTime.now();
      final repo = InMemoryPlantRepository(
        seed: [
          Plant(
            id: 1,
            name: 'Overdue',
            wateringIntervalDays: 3,
            lastWateredAt: now.subtract(const Duration(days: 20)),
            // Due date long in the past — its original nag window has elapsed.
            nextReminderAt: DateTime(now.year, now.month, now.day - 17, 9),
          ),
        ],
      )..emitStream = true;

      final bloc = PlantBloc(
        repository: repo,
        notificationService: notifications,
      )..add(const PlantsSubscriptionRequested());
      await pumpEventQueue();

      // Even though the stored due date is in the past, reconciliation rolls the
      // series forward so the plant still gets future reminders.
      expect(notifications.scheduled, isNotEmpty);
      for (final date in notifications.scheduledDates) {
        expect(date.isAfter(now), isTrue);
      }

      await bloc.close();
    });
  });
}
