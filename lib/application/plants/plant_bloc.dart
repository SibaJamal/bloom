import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:bloom/domain/notifications/i_notification_service.dart';
import 'package:bloom/domain/plants/i_plant_repository.dart';
import 'package:bloom/domain/plants/plant.dart';

part 'plant_event.dart';
part 'plant_state.dart';

/// Coordinates the plants feature: reads the reactive repository stream and
/// keeps watering reminders in sync via the notification service.
///
/// The bloc depends only on domain facades ([IPlantRepository],
/// [INotificationService]), so it has no knowledge of Isar or the
/// notifications plugin.
class PlantBloc extends Bloc<PlantEvent, PlantState> {
  PlantBloc({
    required IPlantRepository repository,
    required INotificationService notificationService,
  })  : _repository = repository,
        _notificationService = notificationService,
        super(const PlantState()) {
    on<PlantsSubscriptionRequested>(_onSubscriptionRequested);
    on<_PlantsUpdated>(_onPlantsUpdated);
    on<PlantAdded>(_onPlantAdded);
    on<PlantUpdated>(_onPlantUpdated);
    on<PlantWatered>(_onPlantWatered);
    on<PlantDeleted>(_onPlantDeleted);
  }

  final IPlantRepository _repository;
  final INotificationService _notificationService;

  /// Local hour of day (24h) at which reminders fire, so notifications land at a
  /// friendly, predictable time instead of whatever second the user acted.
  static const int _reminderHour = 9;

  /// Guards the one-time launch reconciliation so it only runs on the first load
  /// of the plant list, not on every subsequent repository emission.
  bool _remindersReconciled = false;

  Future<void> _onSubscriptionRequested(
    PlantsSubscriptionRequested event,
    Emitter<PlantState> emit,
  ) async {
    emit(state.copyWith(status: PlantStatus.loading));
    // Bridge the repository stream into events so all state transitions flow
    // through the bloc's single event pipeline.
    await emit.onEach<List<Plant>>(
      _repository.watchAll(),
      onData: (plants) => add(_PlantsUpdated(plants)),
      onError: (error, _) => emit(
        state.copyWith(
          status: PlantStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );
  }

  void _onPlantsUpdated(_PlantsUpdated event, Emitter<PlantState> emit) {
    emit(state.copyWith(status: PlantStatus.success, plants: event.plants));

    // On the first load, reconcile every plant's reminders against the OS. This
    // re-arms overdue plants whose pre-queued nag window elapsed while the app
    // was closed, and clears orphaned reminders from deleted plants. Later
    // emissions are already kept in sync by the per-plant handlers below.
    if (!_remindersReconciled) {
      _remindersReconciled = true;
      // Fire-and-forget: notification I/O must not block the UI state update.
      unawaited(_reconcileReminders(event.plants));
    }
  }

  Future<void> _onPlantAdded(
    PlantAdded event,
    Emitter<PlantState> emit,
  ) async {
    try {
      final lastWatered = event.lastWateredAt ?? DateTime.now();
      final plant = Plant(
        name: event.name,
        species: event.species,
        notes: event.notes,
        wateringIntervalDays: event.wateringIntervalDays,
        avatarIndex: event.avatarIndex,
        photoPath: event.photoPath,
        lastWateredAt: lastWatered,
        nextReminderAt:
            _dueReminderAt(lastWatered, event.wateringIntervalDays),
      );

      final saved = await _repository.save(plant);
      await _rescheduleSeriesFor(saved);
    } catch (e) {
      emit(state.copyWith(
        status: PlantStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onPlantUpdated(
    PlantUpdated event,
    Emitter<PlantState> emit,
  ) async {
    try {
      final base = event.plant;
      final last = base.lastWateredAt ?? DateTime.now();
      final updated = base.copyWith(
        name: event.name,
        species: event.species,
        notes: event.notes,
        wateringIntervalDays: event.wateringIntervalDays,
        avatarIndex: event.avatarIndex,
        nextReminderAt: _dueReminderAt(last, event.wateringIntervalDays),
      )
        // Assigned directly (not via copyWith) so a null clears the photo when
        // the user switches back to a built-in avatar.
        ..photoPath = event.photoPath;
      final saved = await _repository.save(updated);
      // Frequency may have changed, so rebuild the whole reminder series.
      await _rescheduleSeriesFor(saved);
    } catch (e) {
      emit(state.copyWith(
        status: PlantStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onPlantWatered(
    PlantWatered event,
    Emitter<PlantState> emit,
  ) async {
    try {
      final now = DateTime.now();
      final updated = event.plant.copyWith(
        lastWateredAt: now,
        nextReminderAt:
            _dueReminderAt(now, event.plant.wateringIntervalDays),
      );
      final saved = await _repository.save(updated);
      // Watering resets the cycle: drop the stale overdue nags and re-arm.
      await _rescheduleSeriesFor(saved);
    } catch (e) {
      emit(state.copyWith(
        status: PlantStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onPlantDeleted(
    PlantDeleted event,
    Emitter<PlantState> emit,
  ) async {
    try {
      await _cancelSeriesFor(event.plant);
      await _repository.delete(event.plant.id);
    } catch (e) {
      emit(state.copyWith(
        status: PlantStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  /// The first reminder timestamp for a plant last watered at [lastWatered]:
  /// the due date (last watered + interval) at [_reminderHour].
  ///
  /// Uses calendar arithmetic rather than adding a raw [Duration] so the result
  /// always lands on the intended local wall-clock hour, even across a DST
  /// boundary (a raw Duration can drift by an hour).
  DateTime _dueReminderAt(DateTime lastWatered, int intervalDays) {
    return DateTime(
      lastWatered.year,
      lastWatered.month,
      lastWatered.day + intervalDays,
      _reminderHour,
    );
  }

  /// Re-arms a plant's reminders: cancels the whole existing series first (so no
  /// stale nags survive a frequency change or a fresh watering) then schedules
  /// the new one.
  Future<void> _rescheduleSeriesFor(Plant plant) async {
    await _cancelSeriesFor(plant);
    await _scheduleSeriesFor(plant);
  }

  /// Pre-queues the plant's reminder series: the due-date reminder (offset 0)
  /// plus a daily "still thirsty" nag for each remaining reserved slot.
  ///
  /// The series starts on the due date, but if the plant is *already overdue*
  /// (its due date is in the past) it starts today instead — this is what lets
  /// launch-time reconciliation re-arm plants whose original nag window elapsed
  /// while the app was closed. Slots that still fall in the past are skipped, so
  /// a plant watered today only queues its future reminders.
  Future<void> _scheduleSeriesFor(Plant plant) async {
    final due = plant.nextReminderAt;
    if (due == null) return;

    final now = DateTime.now();
    final todayAtDueHour =
        DateTime(now.year, now.month, now.day, due.hour, due.minute);
    // Roll an overdue due date forward to today so the nag series still fires.
    final start = due.isBefore(todayAtDueHour) ? todayAtDueHour : due;

    for (var offset = 0; offset < Plant.reminderSlots; offset++) {
      // Same wall-clock hour on each subsequent day (DST-safe).
      final fireAt = DateTime(
        start.year,
        start.month,
        start.day + offset,
        start.hour,
        start.minute,
      );
      if (!fireAt.isAfter(now)) continue;

      final isNag = offset > 0;
      final subject = plant.species ?? 'Your plant';
      await _notificationService.scheduleReminder(
        id: plant.notificationIdForOffset(offset),
        title: isNag
            ? '${plant.name} is still thirsty'
            : 'Time to water ${plant.name}',
        body: isNag
            ? "$subject hasn't been watered yet. Give it a drink!"
            : '$subject needs some water.',
        scheduledDate: fireAt,
      );
    }
  }

  /// Cancels every reminder in a plant's reserved slot range.
  Future<void> _cancelSeriesFor(Plant plant) async {
    for (var offset = 0; offset < Plant.reminderSlots; offset++) {
      await _notificationService.cancelReminder(
        plant.notificationIdForOffset(offset),
      );
    }
  }

  /// Wipes all OS-queued reminders (including orphans from plants deleted while
  /// the app was closed) and rebuilds each plant's series from its current
  /// state. Run once at launch to self-heal the schedule.
  Future<void> _reconcileReminders(List<Plant> plants) async {
    await _notificationService.cancelAll();
    for (final plant in plants) {
      await _scheduleSeriesFor(plant);
    }
  }
}
