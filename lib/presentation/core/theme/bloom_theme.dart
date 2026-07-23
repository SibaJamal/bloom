import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';

/// Builds the app-wide Material 3 theme from the "Botanical Buddies" design
/// system: a warm, pill-shaped, sun-bleached-pastel look with Plus Jakarta Sans
/// headings and Quicksand body text.
abstract final class BloomTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: BloomPalette.primary,
      onPrimary: BloomPalette.onPrimary,
      primaryContainer: BloomPalette.primaryContainer,
      onPrimaryContainer: BloomPalette.onPrimaryContainer,
      inversePrimary: BloomPalette.inversePrimary,
      secondary: BloomPalette.secondary,
      onSecondary: BloomPalette.onSecondary,
      secondaryContainer: BloomPalette.secondaryContainer,
      onSecondaryContainer: BloomPalette.onSecondaryContainer,
      tertiary: BloomPalette.tertiary,
      onTertiary: BloomPalette.onTertiary,
      tertiaryContainer: BloomPalette.tertiaryContainer,
      onTertiaryContainer: BloomPalette.onTertiaryContainer,
      error: BloomPalette.error,
      onError: BloomPalette.onError,
      errorContainer: BloomPalette.errorContainer,
      onErrorContainer: BloomPalette.onErrorContainer,
      surface: BloomPalette.surface,
      onSurface: BloomPalette.onSurface,
      onSurfaceVariant: BloomPalette.onSurfaceVariant,
      surfaceContainerLowest: BloomPalette.surfaceContainerLowest,
      surfaceContainerLow: BloomPalette.surfaceContainerLow,
      surfaceContainer: BloomPalette.surfaceContainer,
      surfaceContainerHigh: BloomPalette.surfaceContainerHigh,
      surfaceContainerHighest: BloomPalette.surfaceContainerHighest,
      surfaceDim: BloomPalette.surfaceDim,
      surfaceBright: BloomPalette.surfaceBright,
      outline: BloomPalette.outline,
      outlineVariant: BloomPalette.outlineVariant,
      inverseSurface: BloomPalette.inverseSurface,
      onInverseSurface: BloomPalette.inverseOnSurface,
      surfaceTint: BloomPalette.surfaceTint,
    );

    final textTheme = _textTheme(colorScheme.onSurface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: BloomPalette.background,
      textTheme: textTheme,
      extensions: const [BloomColors.light],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: BloomPalette.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 28,
          height: 36 / 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: BloomPalette.primary,
        ),
        iconTheme: const IconThemeData(color: BloomPalette.onSurfaceVariant),
      ),
      dividerTheme: const DividerThemeData(
        color: BloomPalette.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: _inputTheme(),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: BloomPalette.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: BloomPalette.inverseOnSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BloomRadius.defaultR),
        ),
      ),
    );
  }

  /// Maps the design system's type scale onto Material's [TextTheme].
  ///
  /// - display / headline / title use **Plus Jakarta Sans** (sturdy, "hugged").
  /// - body / label use **Quicksand** (airy, approachable).
  static TextTheme _textTheme(Color onSurface) {
    final display = GoogleFonts.plusJakartaSansTextTheme();
    final body = GoogleFonts.quicksandTextTheme();

    return TextTheme(
      displayLarge: display.displayLarge?.copyWith(
        fontSize: 40,
        height: 48 / 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: onSurface,
      ),
      displayMedium: display.displayMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      displaySmall: display.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      headlineLarge: display.headlineLarge?.copyWith(
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      headlineMedium: display.headlineMedium?.copyWith(
        fontSize: 28,
        height: 36 / 28,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      headlineSmall: display.headlineSmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      titleLarge: display.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      titleMedium: display.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      titleSmall: display.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      bodyLarge: body.bodyLarge?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w500,
        color: onSurface,
      ),
      bodyMedium: body.bodyMedium?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w500,
        color: onSurface,
      ),
      bodySmall: body.bodySmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: onSurface,
      ),
      labelLarge: body.labelLarge?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      labelMedium: body.labelMedium?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      labelSmall: body.labelSmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
    );
  }

  /// Pill-shaped, soft "sun-bleached" input fields with a glow-style focus.
  static InputDecorationTheme _inputTheme() {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(BloomRadius.defaultR),
      borderSide: BorderSide(color: color, width: width),
    );

    return InputDecorationTheme(
      filled: true,
      fillColor: BloomPalette.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      hintStyle: GoogleFonts.quicksand(
        color: BloomPalette.onSurfaceVariant.withValues(alpha: 0.6),
        fontWeight: FontWeight.w500,
        fontSize: 16,
      ),
      border: border(Colors.transparent, 0),
      enabledBorder: border(Colors.transparent, 0),
      focusedBorder: border(BloomPalette.primaryContainer, 2),
      errorBorder: border(BloomPalette.error, 1.5),
      focusedErrorBorder: border(BloomPalette.error, 2),
    );
  }
}
