/// Spacing and corner-radius tokens from the Botanical Buddies design system.
///
/// The design language is strictly pill-shaped with generous whitespace, so
/// these constants keep every screen on the same rhythm.
abstract final class BloomSpacing {
  /// Base spacing unit (8px grid).
  static const double base = 8;

  /// Horizontal safe margin used on the edge of every screen.
  static const double safeMargin = 24;

  /// Gap between grouped elements / list items.
  static const double gutter = 16;

  /// Large gap that separates major sections.
  static const double sectionGap = 40;
}

/// Corner radii. Sharp corners are forbidden in this design language.
abstract final class BloomRadius {
  static const double sm = 8; // 0.5rem
  static const double defaultR = 16; // 1rem
  static const double md = 24; // 1.5rem
  static const double lg = 32; // 2rem
  static const double xl = 48; // 3rem
  static const double full = 9999;
}
