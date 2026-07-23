import 'package:bloom/domain/plants/plant.dart';

/// The four watering states a plant can be in, derived purely from its
/// `lastWateredAt` + `wateringIntervalDays`. These map 1:1 to the four card
/// designs in "My Garden" and the two card designs in "Today".
enum WateringState {
  /// Overdue — was due on a previous day and still not watered (RED card).
  overdue,

  /// Due today — needs watering today (ORANGE card).
  dueToday,

  /// Already watered today (BLUE card).
  wateredToday,

  /// Not due yet — watered before, next watering is in the future (WHITE card).
  notDue,
}

/// Returns the calendar day (year/month/day) for [date], stripping the time.
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

extension PlantWatering on Plant {
  /// The day this plant is next due to be watered, or `null` if it has never
  /// been watered (in which case it is considered due immediately).
  DateTime? get nextDueDate {
    final last = lastWateredAt;
    if (last == null) return null;
    // Build the date with calendar arithmetic (not Duration) so the result is
    // always local midnight. Adding a raw Duration can land on 23:00/01:00
    // across a DST boundary, which then breaks date equality and set lookups.
    final d = dateOnly(last);
    return DateTime(d.year, d.month, d.day + wateringIntervalDays);
  }

  /// Whether the plant was last watered on [reference]'s calendar day.
  bool wasWateredOn(DateTime reference) {
    final last = lastWateredAt;
    if (last == null) return false;
    return dateOnly(last) == dateOnly(reference);
  }

  /// Computes the [WateringState] relative to [now] (defaults to `DateTime.now`).
  WateringState wateringState([DateTime? now]) {
    final today = dateOnly(now ?? DateTime.now());

    if (wasWateredOn(today)) return WateringState.wateredToday;

    final due = nextDueDate;
    // Never watered -> treat as due today so it surfaces immediately.
    if (due == null) return WateringState.dueToday;

    if (due.isBefore(today)) return WateringState.overdue;
    if (due == today) return WateringState.dueToday;
    return WateringState.notDue;
  }

  /// Whether the plant needs the user to act today (overdue or due today).
  bool needsWater([DateTime? now]) {
    final state = wateringState(now);
    return state == WateringState.overdue || state == WateringState.dueToday;
  }

  /// Whole days until the next watering relative to [now].
  /// Negative when overdue, `0` when due today.
  int daysUntilDue([DateTime? now]) {
    final today = dateOnly(now ?? DateTime.now());
    final due = nextDueDate;
    if (due == null) return 0;
    return due.difference(today).inDays;
  }

  /// Human-friendly "next watering" phrase used on the profile screen.
  String nextWateringLabel([DateTime? now]) {
    if (wasWateredOn(now ?? DateTime.now())) {
      final days = wateringIntervalDays;
      return days == 1 ? 'Tomorrow' : 'In $days days';
    }
    final delta = daysUntilDue(now);
    if (delta < 0) return 'Overdue';
    if (delta == 0) return 'Today';
    if (delta == 1) return 'Tomorrow';
    return 'In $delta days';
  }

  /// "Last watered: ..." phrase used on cards.
  String lastWateredLabel([DateTime? now]) {
    final last = lastWateredAt;
    if (last == null) return 'Not watered yet';
    final today = dateOnly(now ?? DateTime.now());
    final days = today.difference(dateOnly(last)).inDays;
    if (days <= 0) return 'Last watered: today';
    if (days == 1) return 'Last watered: yesterday';
    return 'Last watered: $days days ago';
  }

  /// The short status word shown on garden cards (e.g. "Thirsty", "Happy").
  String statusLabel([DateTime? now]) {
    switch (wateringState(now)) {
      case WateringState.overdue:
        return 'Needs Attention';
      case WateringState.dueToday:
        return 'Thirsty';
      case WateringState.wateredToday:
        return 'Happy';
      case WateringState.notDue:
        return 'Thriving';
    }
  }

  /// Frequency phrase, e.g. "Every 3 days".
  String get frequencyLabel {
    if (wateringIntervalDays == 1) return 'Every day';
    return 'Every $wateringIntervalDays days';
  }
}
