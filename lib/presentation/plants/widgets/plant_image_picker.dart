import 'package:flutter/material.dart';

import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';
import 'package:bloom/presentation/plants/widgets/plant_avatar.dart';

/// Lets the user give a plant its visual identity: either upload a photo from
/// the gallery or pick one of the built-in botanical avatars.
///
/// The widget is presentation-only — the host page owns the actual image
/// picking and file persistence and feeds the result back through
/// [onUploadPhoto] / [onRemovePhoto]. Selecting an avatar via [onAvatarSelected]
/// is expected to clear any active photo (the host handles that), so the two
/// options stay mutually exclusive.
class PlantImagePicker extends StatelessWidget {
  const PlantImagePicker({
    super.key,
    required this.avatarIndex,
    required this.photoPath,
    required this.onAvatarSelected,
    required this.onUploadPhoto,
    required this.onRemovePhoto,
  });

  final int avatarIndex;
  final String? photoPath;
  final ValueChanged<int> onAvatarSelected;
  final VoidCallback onUploadPhoto;
  final VoidCallback onRemovePhoto;

  bool get _hasPhoto => photoPath != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BloomPalette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PlantAvatar(
                avatarIndex: avatarIndex,
                photoPath: photoPath,
                size: 72,
                borderColor: Colors.white,
                borderWidth: 4,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  _hasPhoto
                      ? "Looking good! This photo is your buddy's picture."
                      : 'Upload a photo of your plant, or pick a character below.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: BloomPalette.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.photo_library_rounded,
                  label: _hasPhoto ? 'Change Photo' : 'Upload Photo',
                  onTap: onUploadPhoto,
                ),
              ),
              if (_hasPhoto) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.close_rounded,
                    label: 'Remove',
                    onTap: onRemovePhoto,
                    subtle: true,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _hasPhoto ? 'OR SWITCH TO AN AVATAR' : 'OR PICK AN AVATAR',
            style: theme.textTheme.labelSmall?.copyWith(
              color: BloomPalette.onSurfaceVariant,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: PlantAvatars.all.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final selected = !_hasPhoto && index == avatarIndex;
                return GestureDetector(
                  onTap: () => onAvatarSelected(index),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? BloomPalette.primary
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: PlantAvatar(avatarIndex: index, size: 50),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A compact pill button used for the photo upload/remove actions.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtle = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground =
        subtle ? BloomPalette.onSurfaceVariant : BloomPalette.primary;
    final background = subtle
        ? BloomPalette.surfaceContainerHigh
        : BloomPalette.primaryContainer;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(BloomRadius.full),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(BloomRadius.full),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
