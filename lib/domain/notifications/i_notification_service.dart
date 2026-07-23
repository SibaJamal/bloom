/// Facade for scheduling and cancelling local reminders. Lives in the domain
/// layer so the application layer can schedule reminders without depending on
/// `flutter_local_notifications` directly.
abstract class INotificationService {
  /// Performs plugin + timezone initialization and requests permissions.
  /// Safe to call once during app startup.
  Future<void> initialize();

  /// Whether the OS currently allows this app to post notifications.
  ///
  /// Returns `false` when the user has denied (or later revoked) the
  /// notification permission. On platforms without a permission concept this
  /// resolves to `true`.
  Future<bool> areNotificationsEnabled();

  /// Schedules a one-off reminder identified by [id] to fire at [scheduledDate].
  /// Re-using an existing [id] replaces the previously scheduled reminder.
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  });

  Future<void> cancelReminder(int id);

  Future<void> cancelAll();
}
