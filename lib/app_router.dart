import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'features/alerts/domain/use_cases/notify_budget_alerts_use_case.dart';
import 'features/auth/domain/entities/auth_session.dart';
import 'features/auth/presentation/pages/auth_restore_page.dart';
import 'features/auth/presentation/pages/sign_in_page.dart';
import 'features/auth/presentation/pages/sign_up_page.dart';
import 'features/auth/presentation/view_models/auth_view_model.dart';
import 'features/budgets/presentation/pages/budget_page.dart';
import 'features/history/presentation/pages/history_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/home/presentation/view_models/home_view_model.dart';
import 'features/movements/presentation/pages/movements_page.dart';
import 'features/more/presentation/pages/accounts_page.dart';
import 'features/more/presentation/pages/categories_page.dart';
import 'features/more/presentation/pages/monthly_summary_page.dart';
import 'features/movements/presentation/pages/register_movement_page.dart';
import 'features/shell/presentation/agg_shell.dart';
import 'features/shell/presentation/pages/more_page.dart';
import 'features/transactions/presentation/pages/transaction_form_page.dart';

/// Ruteo de la app y guardián de sesión (S1, S2, S12).
abstract final class AppRouter {
  /// Rutas que no exigen sesión.
  static const Set<String> publicLocations = <String>{
    '/ingresar',
    '/registro',
  };

  /// Ruta de espera mientras se confirma la sesión guardada.
  static const String restoringLocation = '/cargando';

  static GoRouter build({required AuthViewModel? auth}) {
    final historyRefresh = ValueNotifier<int>(0);
    return GoRouter(
      refreshListenable: auth,
      redirect: auth == null ? null : (context, state) => _redirect(auth, state),
      routes: auth == null
          ? <RouteBase>[
              GoRoute(
                path: '/',
                builder: (context, state) => const MovementsPage(),
              ),
              GoRoute(
                path: '/registrar',
                builder: (context, state) => const RegisterMovementPage(),
              ),
            ]
          : <RouteBase>[
              GoRoute(
                path: '/',
                redirect: (context, state) => '/inicio',
              ),
              GoRoute(
                path: restoringLocation,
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
              StatefulShellRoute.indexedStack(
                builder: (context, state, navigationShell) =>
                    AggShell(navigationShell: navigationShell),
                branches: <StatefulShellBranch>[
                  StatefulShellBranch(
                    routes: <RouteBase>[
                      GoRoute(
                        path: '/inicio',
                        builder: (context, state) =>
                            Consumer<AuthViewModel>(
                          builder: (context, auth, _) => HomePage(
                            greetingName: auth.session?.displayName ??
                                AuthSession.fallbackDisplayName,
                            onProfileTap: () => context.go('/mas'),
                            onSeeAll: () => context.go('/historial'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  StatefulShellBranch(
                    routes: <RouteBase>[
                      GoRoute(
                        path: '/historial',
                        builder: (context, state) => _historyPage(
                          context,
                          historyRefresh: historyRefresh,
                        ),
                      ),
                    ],
                  ),
                  StatefulShellBranch(
                    routes: <RouteBase>[
                      GoRoute(
                        path: '/presupuesto',
                        builder: (context, state) => BudgetPage(
                          refreshListenable: historyRefresh,
                        ),
                      ),
                    ],
                  ),
                  StatefulShellBranch(
                    routes: <RouteBase>[
                      GoRoute(
                        path: '/mas',
                        builder: (context, state) => const MorePage(),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'resumen',
                            builder: (context, state) => MonthlySummaryPage(
                              refreshListenable: historyRefresh,
                            ),
                          ),
                          GoRoute(
                            path: 'categorias',
                            builder: (context, state) => CategoriesPage(
                              refreshListenable: historyRefresh,
                            ),
                          ),
                          GoRoute(
                            path: 'cuentas',
                            builder: (context, state) => AccountsPage(
                              refreshListenable: historyRefresh,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                path: '/transaccion',
                builder: (context, state) => _transactionForm(
                  context,
                  historyRefresh: historyRefresh,
                ),
              ),
              GoRoute(
                path: '/movimientos',
                builder: (context, state) => const MovementsPage(),
              ),
              GoRoute(
                path: '/transaccion/:id',
                builder: (context, state) => _transactionForm(
                  context,
                  historyRefresh: historyRefresh,
                  movementId: state.pathParameters['id'],
                ),
              ),
              GoRoute(
                path: '/registrar',
                redirect: (context, state) => '/transaccion',
              ),
            ],
    );
  }

  static Widget _transactionForm(
    BuildContext context, {
    required ValueNotifier<int> historyRefresh,
    String? movementId,
  }) =>
      TransactionFormPage(
        movementId: movementId,
        onSaved: (saved) async {
          final home = context.read<HomeViewModel>();
          final notifyAlerts = context.read<NotifyBudgetAlertsUseCase>();
          final messenger = ScaffoldMessenger.maybeOf(context);
          home.load();
          historyRefresh.value++;
          final outcome = await notifyAlerts(saved);
          final message = outcome.message;
          if (message == null || messenger == null || !messenger.mounted) {
            return;
          }
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(SnackBar(content: Text(message)));
        },
      );

  static Widget _historyPage(
    BuildContext context, {
    required ValueNotifier<int> historyRefresh,
  }) =>
      HistoryPage(
        refreshListenable: historyRefresh,
        onEditMovement: (movementId) async =>
            await context.push<bool>('/transaccion/$movementId') ?? false,
        onDataChanged: () => context.read<HomeViewModel>().load(),
      );

  /// Guardián de rutas: sin sesión solo se llega a las pantallas de
  /// autenticación; con sesión, las pantallas de autenticación devuelven al
  /// usuario a la ruta que había pedido (S1, S2).
  static String? _redirect(AuthViewModel auth, GoRouterState state) {
    final location = state.matchedLocation;
    final isPublic = publicLocations.contains(location);
    final isRestoringLocation = location == restoringLocation;

    if (auth.isRestoring) {
      // Todavía no se confirmó la sesión guardada: una ruta protegida espera
      // sin construirse y conserva el destino pedido.
      if (isRestoringLocation || isPublic) {
        return null;
      }
      final requested = Uri.encodeQueryComponent(state.uri.toString());
      return '$restoringLocation?desde=$requested';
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
}
