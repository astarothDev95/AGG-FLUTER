import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'features/movements/domain/repositories/movement_repository.dart';
import 'features/movements/domain/use_cases/get_movements_use_case.dart';
import 'features/movements/domain/use_cases/register_movement_use_case.dart';
import 'features/movements/presentation/pages/movements_page.dart';
import 'features/movements/presentation/pages/register_movement_page.dart';
import 'features/movements/presentation/view_models/movements_view_model.dart';

/// Raíz de la app: inyecta dependencias y define el ruteo.
class AggApp extends StatefulWidget {
  const AggApp({super.key, required this.movementRepository});

  final MovementRepository movementRepository;

  @override
  State<AggApp> createState() => _AggAppState();
}

class _AggAppState extends State<AggApp> {
  late final GoRouter _router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const MovementsPage(),
      ),
      GoRoute(
        path: '/registrar',
        builder: (context, state) => const RegisterMovementPage(),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<RegisterMovementUseCase>(
          create: (_) => RegisterMovementUseCase(widget.movementRepository),
        ),
        Provider<GetMovementsUseCase>(
          create: (_) => GetMovementsUseCase(widget.movementRepository),
        ),
        ChangeNotifierProvider<MovementsViewModel>(
          create: (context) =>
              MovementsViewModel(context.read<GetMovementsUseCase>())..load(),
        ),
      ],
      child: MaterialApp.router(
        title: 'AGG',
        theme: ThemeData(useMaterial3: true),
        routerConfig: _router,
      ),
    );
  }
}
