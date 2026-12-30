import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import 'platform.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());

/// One gentle reminder a day to come back for the daily puzzle.
class NotificationService {
  static const _reminderId = 1;
  static const _reminderHour = 19;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  /// Asks the phone's permission to show notifications; returns whether it is given.
  Future<bool> requestPermission() async {
    if (!isPhone) return true;
    await _init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  /// Shows [title]/[body] every evening at 7 pm, once the player has given permission.
  Future<void> scheduleDailyReminder({required String title, required String body}) async {
    if (!isPhone) return;
    await _init();

    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, _reminderHour);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));

    await _plugin.zonedSchedule(
      id: _reminderId,
      // The same moment in UTC; it then repeats every day at that time.
      scheduledDate: tz.TZDateTime.from(next, tz.UTC),
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('daily', 'Daily puzzle', importance: Importance.defaultImportance),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelReminder() async {
    if (!isPhone) return;
    await _init();
    await _plugin.cancel(id: _reminderId);
  }
}
