import 'package:flutter/material.dart';

import 'package:bloom/presentation/core/theme/bloom_colors.dart';

/// The shared "Bloom" wordmark app bar used on every screen. Optional trailing
/// [actions] (e.g. edit / delete on the profile screen) and an optional back
/// button for pushed routes.
class BloomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BloomAppBar({super.key, this.actions, this.showBack = false});

  final List<Widget>? actions;
  final bool showBack;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 64,
      automaticallyImplyLeading: false,
      titleSpacing: 24,
      leadingWidth: showBack ? 56 : 0,
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              color: BloomPalette.onSurfaceVariant,
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      title: const Text('Bloom'),
      actions: [
        if (actions != null) ...actions!,
        const SizedBox(width: 12),
      ],
    );
  }
}
