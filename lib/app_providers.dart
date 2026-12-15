import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/remote/remote_client.dart';
import 'core/remote/remote_failure.dart';
import 'features/accounts/data/repositories/remote_account_repository.dart';
import 'features/accounts/domain/repositories/account_repository.dart';
import 'features/alerts/data/android_notification_port.dart';
import 'features/alerts/domain/notification_port.dart';
import 'features/alerts/domain/use_cases/notify_budget_alerts_use_case.dart';
import 'features/budgets/data/repositories/remote_budget_repository.dart';
import 'features/budgets/data/repositories/remote_savings_goal_repository.dart';
import 'features/budgets/domain/repositories/budget_repository.dart';
import 'features/budgets/domain/repositories/savings_goal_repository.dart';
import 'features/budgets/presentation/use_cases/load_budget_page_data_use_case.dart';
import 'features/budgets/presentation/use_cases/save_budget_limit_use_case.dart';
import 'features/budgets/presentation/use_cases/save_savings_goal_use_case.dart';
import 'features/categories/data/repositories/remote_category_repository.dart';
import 'features/categories/domain/repositories/category_repository.dart';
import 'features/finance/domain/use_cases/build_dashboard_use_case.dart';
import 'features/finance/domain/use_cases/calculate_budget_progress_use_case.dart';
import 'features/finance/domain/use_cases/calculate_savings_goal_progress_use_case.dart';
import 'features/finance/domain/use_cases/compare_month_expenses_use_case.dart';
import 'features/finance/domain/use_cases/evaluate_budget_alerts_use_case.dart';
import 'features/finance/domain/use_cases/get_monthly_summary_use_case.dart';
import 'features/history/domain/use_cases/delete_history_movement_use_case.dart';
import 'features/history/domain/use_cases/load_history_use_case.dart';
import 'features/home/domain/use_cases/load_home_dashboard_use_case.dart';
import 'features/home/presentation/view_models/home_view_model.dart';
import 'features/movements/data/repositories/remote_movement_repository.dart';
import 'features/movements/domain/repositories/movement_repository.dart';
import 'features/movements/domain/repositories/remote_movement_repository.dart';
import 'features/movements/domain/use_cases/delete_remote_movement_use_case.dart';
import 'features/movements/domain/use_cases/get_movements_use_case.dart';
import 'features/movements/domain/use_cases/get_remote_movements_use_case.dart';
import 'features/movements/domain/use_cases/register_movement_use_case.dart';
import 'features/movements/domain/use_cases/register_remote_movement_use_case.dart';
import 'features/movements/domain/use_cases/update_remote_movement_use_case.dart';
import 'features/more/domain/use_cases/load_monthly_summary_use_case.dart';
import 'features/movements/presentation/view_models/movements_view_model.dart';
import 'features/transactions/domain/use_cases/create_transaction_account_use_case.dart';
import 'features/transactions/domain/use_cases/create_transaction_category_use_case.dart';
import 'features/transactions/domain/use_cases/load_transaction_form_use_case.dart';
import 'features/transactions/domain/use_cases/save_transaction_use_case.dart';

/// Cliente remoto que falla explícitamente cuando la app se monta sin servicio
/// (pruebas heredadas); nunca simula una respuesta exitosa (S13).
class UnavailableRemoteClient implements RemoteClient {
  const UnavailableRemoteClient();

  @override
  Future<List<Map<String, Object?>>> selectAll(
    String table, {
    Map<String, Object> filters = const <String, Object>{},
    RemoteSort? sort,
  }) =>
      throw const RemoteFailure(RemoteFailure.unreachableMessage);

  @override
  Future<Map<String, Object?>> insert(
    String table,
    Map<String, Object?> values,
  ) =>
      throw const RemoteFailure(RemoteFailure.unreachableMessage);

  @override
  Future<Map<String, Object?>> updateById(
    String table,
    String id,
    Map<String, Object?> values,
  ) =>
      throw const RemoteFailure(RemoteFailure.unreachableMessage);

  @override
  Future<void> deleteById(String table, String id) =>
      throw const RemoteFailure(RemoteFailure.unreachableMessage);
}

/// Providers de la app: repositorios remotos detrás de sus contratos, casos de
/// uso puros y ViewModels que sólo reciben esos contratos (S4, S16).
List<SingleChildWidget> buildAggProviders({
  required MovementRepository movementRepository,
  required RemoteClient remoteClient,
}) {
  return <SingleChildWidget>[
    Provider<RegisterMovementUseCase>(
      create: (_) => RegisterMovementUseCase(movementRepository),
    ),
    Provider<GetMovementsUseCase>(
      create: (_) => GetMovementsUseCase(movementRepository),
    ),
    ChangeNotifierProvider<MovementsViewModel>(
      create: (context) =>
          MovementsViewModel(context.read<GetMovementsUseCase>())..load(),
    ),
    Provider<AccountRepository>(
      create: (_) => RemoteAccountRepository(remoteClient),
    ),
    Provider<CategoryRepository>(
      create: (_) => RemoteCategoryRepository(remoteClient),
    ),
    Provider<RemoteMovementRepository>(
      create: (_) => RemoteClientMovementRepository(remoteClient),
    ),
    Provider<LoadTransactionFormUseCase>(
      create: (context) => LoadTransactionFormUseCase(
        categories: context.read<CategoryRepository>(),
        accounts: context.read<AccountRepository>(),
        movements: context.read<RemoteMovementRepository>(),
      ),
    ),
    Provider<SaveTransactionUseCase>(
      create: (context) => SaveTransactionUseCase(
        register: RegisterRemoteMovementUseCase(
          context.read<RemoteMovementRepository>(),
        ),
        update: UpdateRemoteMovementUseCase(
          context.read<RemoteMovementRepository>(),
        ),
      ),
    ),
    Provider<GetRemoteMovementsUseCase>(
      create: (context) => GetRemoteMovementsUseCase(
        context.read<RemoteMovementRepository>(),
      ),
    ),
    Provider<LoadHistoryUseCase>(
      create: (context) => LoadHistoryUseCase(
        movements: context.read<GetRemoteMovementsUseCase>(),
        categories: context.read<CategoryRepository>(),
        accounts: context.read<AccountRepository>(),
      ),
    ),
    Provider<DeleteHistoryMovementUseCase>(
      create: (context) => DeleteHistoryMovementUseCase(
        DeleteRemoteMovementUseCase(
          context.read<RemoteMovementRepository>(),
        ),
      ),
    ),
    Provider<CreateTransactionCategoryUseCase>(
      create: (context) => CreateTransactionCategoryUseCase(
        context.read<CategoryRepository>(),
      ),
    ),
    Provider<CreateTransactionAccountUseCase>(
      create: (context) => CreateTransactionAccountUseCase(
        context.read<AccountRepository>(),
      ),
    ),
    Provider<BudgetRepository>(
      create: (_) => RemoteBudgetRepository(remoteClient),
    ),
    Provider<SavingsGoalRepository>(
      create: (_) => RemoteSavingsGoalRepository(remoteClient),
    ),
    Provider<CalculateBudgetProgressUseCase>(
      create: (_) => CalculateBudgetProgressUseCase(),
    ),
    Provider<EvaluateBudgetAlertsUseCase>(
      create: (_) => EvaluateBudgetAlertsUseCase(),
    ),
    Provider<NotificationPort>(
      create: (_) => AndroidNotificationPort(
        FlutterLocalNotificationsPlugin(),
      ),
    ),
    Provider<NotifyBudgetAlertsUseCase>(
      create: (context) => NotifyBudgetAlertsUseCase(
        budgets: context.read<BudgetRepository>(),
        categories: context.read<CategoryRepository>(),
        movements: context.read<GetRemoteMovementsUseCase>(),
        evaluate: context.read<EvaluateBudgetAlertsUseCase>(),
        notifications: context.read<NotificationPort>(),
      ),
    ),
    Provider<CalculateSavingsGoalProgressUseCase>(
      create: (_) => CalculateSavingsGoalProgressUseCase(),
    ),
    Provider<GetMonthlySummaryUseCase>(
      create: (_) => GetMonthlySummaryUseCase(),
    ),
    Provider<LoadBudgetPageDataUseCase>(
      create: (context) => LoadBudgetPageDataUseCase(
        budgetRepository: context.read<BudgetRepository>(),
        savingsGoalRepository: context.read<SavingsGoalRepository>(),
        categoryRepository: context.read<CategoryRepository>(),
        getRemoteMovements: context.read<GetRemoteMovementsUseCase>(),
        getMonthlySummary: context.read<GetMonthlySummaryUseCase>(),
        calculateBudgetProgress:
            context.read<CalculateBudgetProgressUseCase>(),
        calculateSavingsGoalProgress:
            context.read<CalculateSavingsGoalProgressUseCase>(),
      ),
    ),
    Provider<SaveBudgetLimitUseCase>(
      create: (context) =>
          SaveBudgetLimitUseCase(context.read<BudgetRepository>()),
    ),
    Provider<SaveSavingsGoalUseCase>(
      create: (context) =>
          SaveSavingsGoalUseCase(context.read<SavingsGoalRepository>()),
    ),
    Provider<BuildDashboardUseCase>(
      create: (_) => BuildDashboardUseCase(),
    ),
    Provider<CompareMonthExpensesUseCase>(
      create: (_) => CompareMonthExpensesUseCase(),
    ),
    Provider<LoadMonthlySummaryUseCase>(
      create: (context) => LoadMonthlySummaryUseCase(
        movements: context.read<GetRemoteMovementsUseCase>(),
        categories: context.read<CategoryRepository>(),
        getMonthlySummary: context.read<GetMonthlySummaryUseCase>(),
        compareMonthExpenses: context.read<CompareMonthExpensesUseCase>(),
      ),
    ),
    Provider<LoadHomeDashboardUseCase>(
      create: (context) => LoadHomeDashboardUseCase(
        movements: context.read<RemoteMovementRepository>(),
        categories: context.read<CategoryRepository>(),
        buildDashboard: context.read<BuildDashboardUseCase>(),
        compareMonthExpenses: context.read<CompareMonthExpensesUseCase>(),
      ),
    ),
    ChangeNotifierProvider<HomeViewModel>(
      create: (context) =>
          HomeViewModel(context.read<LoadHomeDashboardUseCase>()),
    ),
  ];
}
