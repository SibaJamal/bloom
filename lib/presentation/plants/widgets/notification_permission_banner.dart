import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:bloom/domain/notifications/i_notification_service.dart';
import 'package:bloom/presentation/core/theme/bloom_colors.dart';
import 'package:bloom/presentation/core/theme/bloom_spacing.dart';

/// A gentle, self-contained card shown when the OS notification permission is
/// off. It lets the user jump straight to the system notification settings so
/// Bloom can deliver watering reminders again.
///
/// The banner re-checks the permission whenever the app is resumed (e.g. after
/// the user returns from the system settings screen), so it disappears on its
/// own once reminders are enabled — no manual refresh needed.
class NotificationPermissionBanner extends StatefulWidget {
  const NotificationPermissionBanner({super.key});

  @override
  State<NotificationPermissionBanner> createState() =>
      _NotificationPermissionBannerState();
}

class _NotificationPermissionBannerState
    extends State<NotificationPermissionBanner> with WidgetsBindingObserver {
  /// `null` while the first check is in flight; avoids a flash of the banner
  /// before we know the real permission state.
  bool? _enabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    final service = context.read<INotificationService>();
    final enabled = await service.areNotificationsEnabled();
    if (!mounted) return;
    setState(() => _enabled = enabled);
  }

  Future<void> _openSettings() async {
    await AppSettings.openAppSettings(type: AppSettingsType.notification);
    // The lifecycle observer re-checks on resume, so no explicit refresh here.
  }

  @override
  Widget build(BuildContext context) {
    // Hide while unknown or when notifications are already allowed.
    if (_enabled != false) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: BloomSpacing.gutter),
      padding: const EdgeInsets.all(BloomSpacing.gutter),
      decoration: BoxDecoration(
        color: BloomPalette.secondaryContainer,
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: BloomPalette.onSecondaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.notifications_off_rounded,
              color: BloomPalette.secondaryContainer,
              size: 22,
            ),
          ),
          const SizedBox(width: BloomSpacing.gutter),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reminders are turned off',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: BloomPalette.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Turn on notifications so Bloom can remind you when it\'s '
                  'time to water your plants.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: BloomPalette.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: BloomSpacing.base + 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: _openSettings,
                    style: FilledButton.styleFrom(
                      backgroundColor: BloomPalette.secondary,
                      foregroundColor: BloomPalette.onSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                      ),
                    ),
                    icon: const Icon(Icons.notifications_active_rounded,
                        size: 18),
                    label: const Text('Enable reminders'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
