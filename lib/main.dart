import 'package:flutter/material.dart';
import 'package:bloom/domain/notifications/i_notification_service.dart';
import 'package:bloom/domain/plants/i_plant_repository.dart';
import 'package:bloom/infrastructure/core/isar_provider.dart';
import 'package:bloom/infrastructure/notifications/local_notification_service.dart';
import 'package:bloom/infrastructure/plants/isar_plant_repository.dart';
import 'package:bloom/presentation/core/app.dart';

Future<void> main() async {
  // Required before any async platform channel work (Isar libs, notifications).
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Open Isar (offline-first database) and build the repository.
  final isar = await IsarProvider.open();
  final IPlantRepository plantRepository = IsarPlantRepository(isar);

  // 2. Initialize local notifications + timezone database and request perms.
  final INotificationService notificationService = LocalNotificationService();
  await notificationService.initialize();

  // 3. Hand the domain-typed dependencies to the widget tree. State management
  //    (bloc) is provided inside BloomApp via BlocProvider.
  runApp(
    BloomApp(
      plantRepository: plantRepository,
      notificationService: notificationService,
    ),
  );
}
