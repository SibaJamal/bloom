import 'package:flutter/material.dart';

import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';

/// The three primary destinations in the bottom navigation bar.
enum BloomTab { today, myGarden, addPlant }

/// Custom bottom navigation matching the Botanical design: a rounded-top
/// surface-container bar where the active destination is a filled
/// primary-container pill.
class BloomBottomNav extends StatelessWidget {
  const BloomBottomNav({
    super.key,
    required this.current,
    required this.onSelected,
  });

  final BloomTab current;
  final ValueChanged<BloomTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: BloomPalette.surfaceContainer,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BloomRadius.lg),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.calendar_today_rounded,
                  label: 'Today',
                  selected: current == BloomTab.today,
                  onTap: () => onSelected(BloomTab.today),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.local_florist_rounded,
                  label: 'My Garden',
                  selected: current == BloomTab.myGarden,
                  onTap: () => onSelected(BloomTab.myGarden),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.add_circle_outline_rounded,
                  label: 'Add Plant',
                  selected: current == BloomTab.addPlant,
                  onTap: () => onSelected(BloomTab.addPlant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelLarge;

    final foreground = selected
        ? BloomPalette.onPrimaryContainer
        : BloomPalette.onSurfaceVariant;

    // heightFactor: 1 makes the Align size to the child's height (instead of
    // expanding to the unbounded height the bottom-nav slot offers), while the
    // default widthFactor lets it fill its column and centre the pill.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Align(
        heightFactor: 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color:
                selected ? BloomPalette.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(BloomRadius.defaultR),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: foreground),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
