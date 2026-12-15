import 'models/budget_notification.dart';

/// Puerto de notificaciones locales: permite probar sin Android (S10, S17).
abstract interface class NotificationPort {
  /// Comprueba o solicita el permiso de notificaciones.
  ///
  /// Devuelve `false` cuando el permiso fue denegado o las notificaciones
  /// están deshabilitadas; quien llama debe respetarlo sin fallar.
  Future<bool> requestPermission();

  /// Publica una notificación local.
  Future<void> show(BudgetNotification notification);
}
