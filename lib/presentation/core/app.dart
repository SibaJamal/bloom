import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:bloom/application/plants/plant_bloc.dart';
import 'package:bloom/domain/notifications/i_notification_service.dart';
import 'package:bloom/domain/plants/i_plant_repository.dart';
import 'package:bloom/presentation/core/theme/bloom_theme.dart';
import 'package:bloom/presentation/plants/home_shell.dart';

/// Root widget. Wires the concrete (but domain-typed) dependencies down to the
/// widget tree using provider widgets so the presentation layer only ever sees
/// the domain facades.
class BloomApp extends StatelessWidget {
  const BloomApp({
    super.key,
    required this.plantRepository,
    required this.notificationService,
  });

  final IPlantRepository plantRepository;
  final INotificationService notificationService;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<IPlantRepository>.value(value: plantRepository),
        RepositoryProvider<INotificationService>.value(
          value: notificationService,
        ),
      ],
      child: BlocProvider(
        create: (_) => PlantBloc(
          repository: plantRepository,
          notificationService: notificationService,
        )..add(const PlantsSubscriptionRequested()),
        child: MaterialApp(
          title: 'Bloom',
          debugShowCheckedModeBanner: false,
          theme: BloomTheme.light(),
          home: const HomeShell(),
        ),
      ),
    );
  }
}
