import 'package:flutter/material.dart';

/// The full "Botanical Buddies" color palette, sourced verbatim from the Stitch
/// design system (DESIGN.md). Material's [ColorScheme] only exposes a subset of
/// these roles, so the extra Material 3 "fixed" tokens live in [BloomColors]
/// (a [ThemeExtension]) and are surfaced through [BuildContextBloomColors].
abstract final class BloomPalette {
  static const surface = Color(0xFFF8FBF1);
  static const surfaceDim = Color(0xFFD8DBD2);
  static const surfaceBright = Color(0xFFF8FBF1);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF2F5EB);
  static const surfaceContainer = Color(0xFFECEFE5);
  static const surfaceContainerHigh = Color(0xFFE6E9E0);
  static const surfaceContainerHighest = Color(0xFFE1E4DA);
  static const onSurface = Color(0xFF191D17);
  static const onSurfaceVariant = Color(0xFF41493D);
  static const inverseSurface = Color(0xFF2E322B);
  static const inverseOnSurface = Color(0xFFEFF2E8);
  static const outline = Color(0xFF717A6C);
  static const outlineVariant = Color(0xFFC1C9BA);
  static const surfaceTint = Color(0xFF2E6B27);

  static const primary = Color(0xFF2E6B27);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF7DBE6F);
  static const onPrimaryContainer = Color(0xFF0C4D0B);
  static const inversePrimary = Color(0xFF95D785);

  static const secondary = Color(0xFF8D4F1E);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFFDAC73);
  static const onSecondaryContainer = Color(0xFF773E0E);

  static const tertiary = Color(0xFF445E8D);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFF95AFE2);
  static const onTertiaryContainer = Color(0xFF26426E);

  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  static const primaryFixed = Color(0xFFB0F49F);
  static const primaryFixedDim = Color(0xFF95D785);
  static const onPrimaryFixed = Color(0xFF002201);
  static const onPrimaryFixedVariant = Color(0xFF135210);

  static const secondaryFixed = Color(0xFFFFDCC6);
  static const secondaryFixedDim = Color(0xFFFFB786);
  static const onSecondaryFixed = Color(0xFF311300);
  static const onSecondaryFixedVariant = Color(0xFF703807);

  static const tertiaryFixed = Color(0xFFD7E3FF);
  static const tertiaryFixedDim = Color(0xFFADC7FC);
  static const onTertiaryFixed = Color(0xFF001B3F);
  static const onTertiaryFixedVariant = Color(0xFF2C4774);

  static const background = Color(0xFFF8FBF1);
  static const onBackground = Color(0xFF191D17);
  static const surfaceVariant = Color(0xFFE1E4DA);
}

/// Material 3 "fixed" accent tokens plus the extra container tones the Bloom
/// designs rely on but which the stock [ColorScheme] does not expose.
///
/// Access via `Theme.of(context).extension<BloomColors>()!` or the
/// `context.bloom` shortcut.
@immutable
class BloomColors extends ThemeExtension<BloomColors> {
  const BloomColors({
    required this.primaryFixed,
    required this.primaryFixedDim,
    required this.onPrimaryFixed,
    required this.onPrimaryFixedVariant,
    required this.secondaryFixed,
    required this.secondaryFixedDim,
    required this.onSecondaryFixed,
    required this.onSecondaryFixedVariant,
    required this.tertiaryFixed,
    required this.tertiaryFixedDim,
    required this.onTertiaryFixed,
    required this.onTertiaryFixedVariant,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
  });

  final Color primaryFixed;
  final Color primaryFixedDim;
  final Color onPrimaryFixed;
  final Color onPrimaryFixedVariant;
  final Color secondaryFixed;
  final Color secondaryFixedDim;
  final Color onSecondaryFixed;
  final Color onSecondaryFixedVariant;
  final Color tertiaryFixed;
  final Color tertiaryFixedDim;
  final Color onTertiaryFixed;
  final Color onTertiaryFixedVariant;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;

  static const light = BloomColors(
    primaryFixed: BloomPalette.primaryFixed,
    primaryFixedDim: BloomPalette.primaryFixedDim,
    onPrimaryFixed: BloomPalette.onPrimaryFixed,
    onPrimaryFixedVariant: BloomPalette.onPrimaryFixedVariant,
    secondaryFixed: BloomPalette.secondaryFixed,
    secondaryFixedDim: BloomPalette.secondaryFixedDim,
    onSecondaryFixed: BloomPalette.onSecondaryFixed,
    onSecondaryFixedVariant: BloomPalette.onSecondaryFixedVariant,
    tertiaryFixed: BloomPalette.tertiaryFixed,
    tertiaryFixedDim: BloomPalette.tertiaryFixedDim,
    onTertiaryFixed: BloomPalette.onTertiaryFixed,
    onTertiaryFixedVariant: BloomPalette.onTertiaryFixedVariant,
    surfaceContainerLowest: BloomPalette.surfaceContainerLowest,
    surfaceContainerLow: BloomPalette.surfaceContainerLow,
    surfaceContainer: BloomPalette.surfaceContainer,
    surfaceContainerHigh: BloomPalette.surfaceContainerHigh,
    surfaceContainerHighest: BloomPalette.surfaceContainerHighest,
  );

  @override
  BloomColors copyWith({
    Color? primaryFixed,
    Color? primaryFixedDim,
    Color? onPrimaryFixed,
    Color? onPrimaryFixedVariant,
    Color? secondaryFixed,
    Color? secondaryFixedDim,
    Color? onSecondaryFixed,
    Color? onSecondaryFixedVariant,
    Color? tertiaryFixed,
    Color? tertiaryFixedDim,
    Color? onTertiaryFixed,
    Color? onTertiaryFixedVariant,
    Color? surfaceContainerLowest,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceContainerHighest,
  }) {
    return BloomColors(
      primaryFixed: primaryFixed ?? this.primaryFixed,
      primaryFixedDim: primaryFixedDim ?? this.primaryFixedDim,
      onPrimaryFixed: onPrimaryFixed ?? this.onPrimaryFixed,
      onPrimaryFixedVariant:
          onPrimaryFixedVariant ?? this.onPrimaryFixedVariant,
      secondaryFixed: secondaryFixed ?? this.secondaryFixed,
      secondaryFixedDim: secondaryFixedDim ?? this.secondaryFixedDim,
      onSecondaryFixed: onSecondaryFixed ?? this.onSecondaryFixed,
      onSecondaryFixedVariant:
          onSecondaryFixedVariant ?? this.onSecondaryFixedVariant,
      tertiaryFixed: tertiaryFixed ?? this.tertiaryFixed,
      tertiaryFixedDim: tertiaryFixedDim ?? this.tertiaryFixedDim,
      onTertiaryFixed: onTertiaryFixed ?? this.onTertiaryFixed,
      onTertiaryFixedVariant:
          onTertiaryFixedVariant ?? this.onTertiaryFixedVariant,
      surfaceContainerLowest:
          surfaceContainerLowest ?? this.surfaceContainerLowest,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      surfaceContainerHighest:
          surfaceContainerHighest ?? this.surfaceContainerHighest,
    );
  }

  @override
  BloomColors lerp(ThemeExtension<BloomColors>? other, double t) {
    if (other is! BloomColors) return this;
    return BloomColors(
      primaryFixed: Color.lerp(primaryFixed, other.primaryFixed, t)!,
      primaryFixedDim: Color.lerp(primaryFixedDim, other.primaryFixedDim, t)!,
      onPrimaryFixed: Color.lerp(onPrimaryFixed, other.onPrimaryFixed, t)!,
      onPrimaryFixedVariant:
          Color.lerp(onPrimaryFixedVariant, other.onPrimaryFixedVariant, t)!,
      secondaryFixed: Color.lerp(secondaryFixed, other.secondaryFixed, t)!,
      secondaryFixedDim:
          Color.lerp(secondaryFixedDim, other.secondaryFixedDim, t)!,
      onSecondaryFixed:
          Color.lerp(onSecondaryFixed, other.onSecondaryFixed, t)!,
      onSecondaryFixedVariant: Color.lerp(
        onSecondaryFixedVariant,
        other.onSecondaryFixedVariant,
        t,
      )!,
      tertiaryFixed: Color.lerp(tertiaryFixed, other.tertiaryFixed, t)!,
      tertiaryFixedDim:
          Color.lerp(tertiaryFixedDim, other.tertiaryFixedDim, t)!,
      onTertiaryFixed: Color.lerp(onTertiaryFixed, other.onTertiaryFixed, t)!,
      onTertiaryFixedVariant: Color.lerp(
        onTertiaryFixedVariant,
        other.onTertiaryFixedVariant,
        t,
      )!,
      surfaceContainerLowest: Color.lerp(
        surfaceContainerLowest,
        other.surfaceContainerLowest,
        t,
      )!,
      surfaceContainerLow:
          Color.lerp(surfaceContainerLow, other.surfaceContainerLow, t)!,
      surfaceContainer:
          Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceContainerHigh:
          Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
      surfaceContainerHighest: Color.lerp(
        surfaceContainerHighest,
        other.surfaceContainerHighest,
        t,
      )!,
    );
  }
}

/// Convenience accessor: `context.bloom.secondaryFixed`.
extension BuildContextBloomColors on BuildContext {
  BloomColors get bloom => Theme.of(this).extension<BloomColors>()!;
}
