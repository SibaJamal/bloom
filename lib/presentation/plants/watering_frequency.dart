/// The watering-frequency presets offered on the Add / Edit screens, matching
/// the design's chip options. Each maps to an interval in days.
enum WateringFrequency {
  daily('Daily', 1),
  everyThreeDays('Every 3 Days', 3),
  weekly('Weekly', 7),
  biWeekly('Bi-weekly', 14),
  monthly('Monthly', 30);

  const WateringFrequency(this.label, this.days);

  final String label;
  final int days;

  /// Picks the preset whose interval is closest to [days] so an existing
  /// plant's frequency preselects a chip when editing.
  static WateringFrequency closestTo(int days) {
    return WateringFrequency.values.reduce(
      (a, b) => (a.days - days).abs() <= (b.days - days).abs() ? a : b,
    );
  }
}
