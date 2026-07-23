import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bloom/domain/notifications/i_notification_service.dart';
import 'package:bloom/domain/plants/i_plant_repository.dart';
import 'package:bloom/domain/plants/plant.dart';
import 'package:bloom/presentation/core/app.dart';

/// In-memory [IPlantRepository] used to test the UI without Isar. This is only
/// possible because the presentation/application layers depend on the facade.
class FakePlantRepository implements IPlantRepository {
  final List<Plant> _plants = [];

  @override
  Stream<List<Plant>> watchAll() => Stream.value(List.unmodifiable(_plants));

  @override
  Future<List<Plant>> getAll() async => List.unmodifiable(_plants);

  @override
  Future<Plant?> getById(int id) async =>
      _plants.where((p) => p.id == id).firstOrNull;

  FakePlantRepository([List<Plant>? seed]) {
    if (seed != null) _plants.addAll(seed);
  }

  @override
  Future<Plant> save(Plant plant) async {
    _plants.add(plant);
    return plant;
  }

  @override
  Future<void> delete(int id) async {
    _plants.removeWhere((p) => p.id == id);
  }
}

/// No-op notification service for tests.
class FakeNotificationService implements INotificationService {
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
  }) async {}

  @override
  Future<void> cancelReminder(int id) async {}

  @override
  Future<void> cancelAll() async {}
}

void main() {
  testWidgets('shows the sleeping empty state when there are no plants',
      (tester) async {
    await tester.pumpWidget(
      BloomApp(
        plantRepository: FakePlantRepository(),
        notificationService: FakeNotificationService(),
      ),
    );
    await tester.pumpAndSettle();

    // The default tab is "Today"; with no plants it shows the empty state and
    // the unified "Add Your First Plant" call-to-action.
    expect(find.text('Add Your First Plant'), findsOneWidget);
  });

  testWidgets('renders every garden card state and opens a profile',
      (tester) async {
    // Use a tall phone-sized surface so all four cards lay out at once
    // (ListView builds children lazily around the viewport).
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now();
    final plants = [
      // Overdue (red): due date well in the past.
      Plant(
        id: 1,
        name: 'Golden Pothos',
        wateringIntervalDays: 3,
        avatarIndex: 1,
        lastWateredAt: now.subtract(const Duration(days: 11)),
      ),
      // Due today (orange): watered exactly one interval ago.
      Plant(
        id: 2,
        name: 'Red Rose',
        wateringIntervalDays: 3,
        avatarIndex: 0,
        lastWateredAt: now.subtract(const Duration(days: 3)),
      ),
      // Watered today (blue).
      Plant(
        id: 3,
        name: 'Bluebell',
        wateringIntervalDays: 5,
        avatarIndex: 2,
        lastWateredAt: now,
      ),
      // Not due (white): recently watered, long interval.
      Plant(
        id: 4,
        name: 'Prickly Pear',
        wateringIntervalDays: 21,
        avatarIndex: 3,
        lastWateredAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    await tester.pumpWidget(
      BloomApp(
        plantRepository: FakePlantRepository(plants),
        notificationService: FakeNotificationService(),
      ),
    );
    await tester.pumpAndSettle();

    // The overdue plant surfaces as a task on the default Today tab.
    expect(find.text('Golden Pothos'), findsOneWidget);

    // Switch to the My Garden tab via the bottom navigation.
    await tester.tap(find.text('My Garden'));
    await tester.pumpAndSettle();

    // All four cards render with their derived status labels (no overflow).
    expect(find.text('Golden Pothos'), findsOneWidget);
    expect(find.text('Needs Attention'), findsOneWidget); // overdue
    expect(find.text('Thirsty'), findsOneWidget); // due today
    expect(find.text('Happy'), findsOneWidget); // watered today
    expect(find.text('Thriving'), findsOneWidget); // not due

    // Two cards (overdue + due today) expose a Water Now action.
    expect(find.text('Water Now'), findsNWidgets(2));

    // Tapping a card opens the plant profile.
    await tester.tap(find.text('Bluebell'));
    await tester.pumpAndSettle();
    expect(find.text('NEXT WATERING'), findsOneWidget);
    expect(find.text('Remove from Garden'), findsOneWidget);
  });
}
