import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/use_cases/sign_in_use_case.dart';
import 'features/auth/domain/use_cases/sign_up_use_case.dart';
import 'features/auth/presentation/pages/auth_home_page.dart';
import 'features/auth/presentation/pages/auth_restore_page.dart';
import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/auth/presentation/pages/sign_up_page.dart';
import 'features/auth/presentation/view_models/auth_view_model.dart';
import 'features/movements/domain/repositories/movement_repository.dart';
import 'features/movements/domain/use_cases/get_movements_use_case.dart';
import 'features/movements/domain/use_cases/register_movement_use_case.dart';
import 'features/movements/presentation/pages/movements_page.dart';
import 'features/movements/presentation/pages/register_movement_page.dart';
import 'features/movements/presentation/view_models/movements_view_model.dart';
import 'ui/agg_theme.dart';

/// Raíz de la app: inyecta dependencias y define el ruteo.
class AggApp extends StatefulWidget {
  const AggApp({
    super.key,
    required this.movementRepository,
    this.authRepository,
  });

  /// Repositorio del flujo de movimientos de esta etapa.
  final MovementRepository movementRepository;

  /// Repositorio de autenticación.
  ///
  /// Cuando es nulo la app se monta sin sesión y sin guardián de rutas: es el
  /// flujo local de la etapa anterior, que las tareas T6/T7 reemplazan por el
  /// flujo remoto. `main.dart` entrega siempre el repositorio remoto, así que la
  /// app real siempre exige sesión.
  final AuthRepository? authRepository;

  @override
  State<AggApp> createState() => _AggAppState();
}

class _AggAppState extends State<AggApp> {
  /// Rutas que no exigen sesión.
  static const Set<String> _publicLocations = <String>{
    '/ingresar',
    '/registro',
  };

  /// Ruta de espera mientras se confirma la sesión guardada.
  static const String _restoringLocation = '/cargando';

  late final AuthViewModel? _authViewModel = _buildAuthViewModel();
  late final GoRouter _router = _buildRouter();

  AuthViewModel? _buildAuthViewModel() {
    final repository = widget.authRepository;
    if (repository == null) {
      return null;
    }
    final viewModel = AuthViewModel(
      SignInUseCase(repository),
      SignUpUseCase(repository),
      repository,
    );
    unawaited(viewModel.restore());
    return viewModel;
  }

  GoRouter _buildRouter() {
    final auth = _authViewModel;
    return GoRouter(
      refreshListenable: auth,
      redirect: auth == null ? null : (context, state) => _redirect(auth, state),
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) =>
              auth == null ? const MovementsPage() : const AuthHomePage(),
        ),
        if (auth != null) ...[
          GoRoute(
            path: _restoringLocation,
            builder: (context, state) => const AuthRestorePage(),
          ),
          GoRoute(
            path: '/ingresar',
            builder: (context, state) => const SignInPage(),
          ),
          GoRoute(
            path: '/registro',
            builder: (context, state) => const SignUpPage(),
          ),
          GoRoute(
            path: '/movimientos',
            builder: (context, state) => const MovementsPage(),
          ),
        ],
        // El flujo de movimientos de esta etapa sigue montado; T6/T7 lo pasan
        // a los repositorios remotos.
        GoRoute(
          path: '/registrar',
          builder: (context, state) => const RegisterMovementPage(),
        ),
      ],
    );
  }

  /// Guardián de rutas: sin sesión solo se llega a las pantallas de
  /// autenticación; con sesión, las pantallas de autenticación devuelven al
  /// usuario a la ruta que había pedido (S1, S2).
  static String? _redirect(AuthViewModel auth, GoRouterState state) {
    final location = state.matchedLocation;
    final isPublic = _publicLocations.contains(location);
    final isRestoringLocation = location == _restoringLocation;

    if (auth.isRestoring) {
      // Todavía no se confirmó la sesión guardada: una ruta protegida espera
      // sin construirse y conserva el destino pedido.
      if (isRestoringLocation || isPublic) {
        return null;
      }
      final requested = Uri.encodeQueryComponent(state.uri.toString());
      return '$_restoringLocation?desde=$requested';
    }

    if (isRestoringLocation) {
      final requested = state.uri.queryParameters['desde'];
      if (auth.isSignedIn) {
        return requested == null || requested.isEmpty ? '/' : requested;
      }
      return requested == null || requested.isEmpty
          ? '/ingresar'
          : '/ingresar?desde=${Uri.encodeQueryComponent(requested)}';
    }

    if (!auth.isSignedIn) {
      if (isPublic) {
        return null;
      }
      final requested = Uri.encodeQueryComponent(state.uri.toString());
      return '/ingresar?desde=$requested';
    }

    if (isPublic) {
      final requested = state.uri.queryParameters['desde'];
      return requested == null || requested.isEmpty ? '/' : requested;
    }

    return null;
  }

  @override
  void dispose() {
    _router.dispose();
    _authViewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = _authViewModel;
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
        if (auth != null) ChangeNotifierProvider<AuthViewModel>.value(value: auth),
      ],
      child: MaterialApp.router(
        title: 'AGG',
        debugShowCheckedModeBanner: false,
        theme: AggTheme.light(),
        darkTheme: AggTheme.dark(),
        themeMode: ThemeMode.system,
        routerConfig: _router,
      ),
    );
  }
}

/// App que se muestra cuando la compilación no define la configuración de
/// Supabase: informa qué falta en lugar de arrancar sin servicio remoto (S6).
class AggConfigurationErrorApp extends StatelessWidget {
  const AggConfigurationErrorApp({super.key, required this.message});

  /// Texto que explica qué configuración falta.
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AGG',
      debugShowCheckedModeBanner: false,
      theme: AggTheme.light(),
      darkTheme: AggTheme.dark(),
      themeMode: ThemeMode.system,
      home: Scaffold(
        appBar: AppBar(title: const Text('AGG')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(message, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
