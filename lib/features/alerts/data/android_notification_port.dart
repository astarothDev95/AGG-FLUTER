import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/budget_alert_messages.dart';
import '../domain/models/budget_notification.dart';
import '../domain/notification_port.dart';

/// Implementación Android sobre `flutter_local_notifications` (S10).
class AndroidNotificationPort implements NotificationPort {
  AndroidNotificationPort(this._plugin);

  static const String _channelId = 'budget_alerts';
  static const String _initialIcon = 'ic_agg_mark';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_initialIcon),
      ),
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _ensureInitialized();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) {
        return false;
      }
      // En Android 13+ solicita POST_NOTIFICATIONS; en versiones anteriores
      // devuelve si las notificaciones están habilitadas.
      final granted = await android.requestNotificationsPermission() ?? false;
      if (!granted) {
        return false;
      }
      return await android.areNotificationsEnabled() ?? true;
    } catch (_) {
      // Un permiso denegado o un canal no disponible nunca debe romper la app.
      return false;
    }
  }

  @override
  Future<void> show(BudgetNotification notification) async {
    await _ensureInitialized();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        BudgetAlertMessages.channelName,
        channelDescription: 'Avisos de umbrales de presupuesto',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.show(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      notificationDetails: details,
    );
  }
}
