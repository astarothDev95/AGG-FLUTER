import 'package:agg/features/budgets/domain/entities/budget.dart';
import 'package:agg/features/budgets/domain/repositories/budget_repository.dart';
import 'package:agg/features/categories/domain/entities/category.dart';
import 'package:agg/features/categories/domain/repositories/category_repository.dart';
import 'package:agg/features/finance/domain/entities/finance_transaction.dart';
import 'package:agg/features/finance/domain/models/budget_progress.dart';
import 'package:agg/features/finance/domain/use_cases/evaluate_budget_alerts_use_case.dart';
import 'package:agg/features/movements/domain/entities/registered_movement.dart';
import 'package:agg/features/movements/domain/use_cases/get_remote_movements_use_case.dart';
import 'package:agg/features/transactions/domain/models/saved_transaction.dart';

import '../budget_alert_messages.dart';
import '../models/budget_alert_outcome.dart';
import '../models/budget_notification.dart';
import '../notification_port.dart';

/// Evalúa y notifica los cruces de presupuesto tras guardar un gasto (S10).
///
/// Reconstruye el estado previo al guardado a partir de los movimientos
/// remotos y del movimiento anterior de una edición, y nunca modifica el
/// gasto ya confirmado.
class NotifyBudgetAlertsUseCase {
  const NotifyBudgetAlertsUseCase({
    required this._budgets,
    required this._categories,
    required this._movements,
    required this._evaluate,
    required this._notifications,
  });

  final BudgetRepository _budgets;
  final CategoryRepository _categories;
  final GetRemoteMovementsUseCase _movements;
  final EvaluateBudgetAlertsUseCase _evaluate;
  final NotificationPort _notifications;

  Future<BudgetAlertOutcome> call(SavedTransaction saved) async {
    final movement = saved.movement;
    if (movement.type != CategoryType.expense) {
      return BudgetAlertOutcome.none;
    }

    final List<Budget> budgets;
    final List<Category> categories;
    final List<BudgetAlert> alerts;
    try {
      budgets = await _budgets.getAll();
      categories = await _categories.getAll();
      final after = await _movements();
      final before = _beforeChange(after, saved);
      alerts = _evaluate(
        input: _toFinance(movement),
        transactions: before.map(_toFinance).toList(growable: false),
        budgets: budgets.map(_toLimit).toList(growable: false),
        previous: saved.previous == null
            ? null
            : _toFinance(saved.previous!),
      );
    } catch (_) {
      return BudgetAlertOutcome.evaluationFailed;
    }

    if (alerts.isEmpty) {
      return BudgetAlertOutcome.none;
    }

    final notifications = _buildNotifications(alerts, budgets, categories);
    try {
      final granted = await _notifications.requestPermission();
      if (!granted) {
        return BudgetAlertOutcome.crossed;
      }
      for (final notification in notifications) {
        await _notifications.show(notification);
      }
    } catch (_) {
      return BudgetAlertOutcome.evaluationFailed;
    }
    return BudgetAlertOutcome.crossed;
  }

  /// Estado previo al guardado: sin el movimiento nuevo y con el anterior
  /// cuando se trata de una edición.
  static List<RegisteredMovement> _beforeChange(
    List<RegisteredMovement> after,
    SavedTransaction saved,
  ) {
    final result = <RegisteredMovement>[
      for (final movement in after)
        if (movement.id != saved.movement.id) movement,
    ];
    final previous = saved.previous;
    if (previous != null) {
      result.add(previous);
    }
    return result;
  }

  static List<BudgetNotification> _buildNotifications(
    List<BudgetAlert> alerts,
    List<Budget> budgets,
    List<Category> categories,
  ) {
    final budgetsById = <String, Budget>{
      for (final budget in budgets) budget.id: budget,
    };
    final categoriesById = <String, Category>{
      for (final category in categories) category.id: category,
    };
    final notifications = <BudgetNotification>[];
    for (final alert in alerts) {
      final budget = budgetsById[alert.budgetId];
      if (budget == null) {
        continue;
      }
      final categoryId = budget.categoryId;
      final categoryName = categoryId == null
          ? null
          : categoriesById[categoryId]?.name ?? categoryId;
      notifications.add(
        BudgetNotification(
          id: _notificationId(alert),
          title: BudgetAlertMessages.notificationTitle,
          body: BudgetAlertMessages.notificationBody(
            thresholdPercent: alert.thresholdPercent,
            categoryName: categoryName,
          ),
        ),
      );
    }
    return notifications;
  }

  static int _notificationId(BudgetAlert alert) =>
      '${alert.budgetId}|${alert.month.toIso8601String()}|'
              '${alert.thresholdPercent}'
          .hashCode &
      0x7fffffff;

  static BudgetLimit _toLimit(Budget budget) => BudgetLimit(
        id: budget.id,
        categoryId: budget.categoryId,
        limit: budget.limit,
      );

  static FinanceTransaction _toFinance(RegisteredMovement movement) =>
      FinanceTransaction(
        type: movement.type == CategoryType.income
            ? FinanceTransactionType.income
            : FinanceTransactionType.expense,
        amount: movement.amount,
        categoryId: movement.categoryId,
        date: movement.date,
      );
}
