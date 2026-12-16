import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'app_providers.dart';
import 'app_router.dart';
import 'core/remote/remote_client.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/use_cases/sign_in_use_case.dart';
import 'features/auth/domain/use_cases/sign_up_use_case.dart';
import 'features/auth/presentation/view_models/auth_view_model.dart';
import 'ui/agg_theme.dart';

/// Raíz de la app: inyecta dependencias y define el ruteo.
class AggApp extends StatefulWidget {
  const AggApp({
    super.key,
    required this.authRepository,
    required this.remoteClient,
  });

  /// Repositorio de autenticación.
  final AuthRepository authRepository;

  /// Acceso a las tablas remotas del usuario autenticado (T5, S13).
  ///
  /// `main.dart` entrega [SupabaseRemoteClient] sobre el cliente ya inicializado;
  /// las pruebas inyectan un doble escrito a mano.
  final RemoteClient remoteClient;

  @override
  State<AggApp> createState() => _AggAppState();
}

class _AggAppState extends State<AggApp> {
  late final AuthViewModel _authViewModel = _buildAuthViewModel();
  late final GoRouter _router = AppRouter.build(auth: _authViewModel);

  AuthViewModel _buildAuthViewModel() {
    final repository = widget.authRepository;
    final viewModel = AuthViewModel(
      SignInUseCase(repository),
      SignUpUseCase(repository),
      repository,
    );
    unawaited(viewModel.restore());
    return viewModel;
  }

  @override
  void dispose() {
    _router.dispose();
    _authViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ...buildAggProviders(remoteClient: widget.remoteClient),
        ChangeNotifierProvider<AuthViewModel>.value(value: _authViewModel),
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
