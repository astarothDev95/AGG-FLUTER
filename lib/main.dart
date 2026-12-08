import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/movements/data/datasources/movement_local_data_source.dart';
import 'features/movements/data/repositories/local_movement_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    AggApp(
      movementRepository: LocalMovementRepository(
        MovementLocalDataSource(preferences),
      ),
    ),
  );
}
