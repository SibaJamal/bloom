import 'dart:io';

import 'package:flutter/material.dart';

import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';

/// One of the built-in "botanical buddy" avatars. Each plant stores an
/// [avatarIndex] into [PlantAvatars.all] so its character stays identical on
/// every screen (Today, My Garden, Profile, Edit).
class PlantAvatarStyle {
  const PlantAvatarStyle(this.emoji, this.background);

  final String emoji;
  final Color background;
}

abstract final class PlantAvatars {
  static const all = <PlantAvatarStyle>[
    PlantAvatarStyle('🌹', BloomPalette.secondaryFixed),
    PlantAvatarStyle('🌻', BloomPalette.primaryFixed),
    PlantAvatarStyle('🌷', BloomPalette.tertiaryFixed),
    PlantAvatarStyle('🌵', BloomPalette.primaryFixedDim),
    PlantAvatarStyle('🪴', BloomPalette.secondaryFixedDim),
    PlantAvatarStyle('🌸', BloomPalette.tertiaryFixedDim),
    PlantAvatarStyle('🌼', BloomPalette.primaryContainer),
    PlantAvatarStyle('🌿', BloomPalette.surfaceContainerHigh),
  ];

  static PlantAvatarStyle byIndex(int index) => all[index % all.length];
}

/// Renders a plant's picture as a soft, rounded "island". When [photoPath]
/// points at an existing image it shows that photo; otherwise it falls back to
/// the built-in emoji avatar at [avatarIndex]. Shapes: [BoxShape.circle] for
/// profile/garden, or a rounded square for the compact Today task thumbnail.
class PlantAvatar extends StatelessWidget {
  const PlantAvatar({
    super.key,
    required this.avatarIndex,
    this.photoPath,
    this.size = 64,
    this.shape = BoxShape.circle,
    this.borderRadius,
    this.borderColor,
    this.borderWidth = 0,
  });

  final int avatarIndex;
  final String? photoPath;
  final double size;
  final BoxShape shape;
  final double? borderRadius;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final style = PlantAvatars.byIndex(avatarIndex);
    final radius = shape == BoxShape.circle
        ? null
        : BorderRadius.circular(borderRadius ?? BloomRadius.defaultR);

    final photo = photoPath;
    final hasPhoto = photo != null && File(photo).existsSync();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: style.background,
        shape: shape,
        borderRadius: radius,
        border: borderWidth > 0
            ? Border.all(
                color: borderColor ?? Colors.white,
                width: borderWidth,
              )
            : null,
        image: hasPhoto
            ? DecorationImage(image: FileImage(File(photo)), fit: BoxFit.cover)
            : null,
      ),
      alignment: Alignment.center,
      child: hasPhoto
          ? null
          : Text(style.emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}
