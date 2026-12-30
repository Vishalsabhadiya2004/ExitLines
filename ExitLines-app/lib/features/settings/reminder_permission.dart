import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/services/notification_service.dart';
import 'settings_controller.dart';

final reminderPermissionProvider = Provider<ReminderPermission>(ReminderPermission.new);

/// Decides when to ask for the phone's notification permission.
class ReminderPermission {
  const ReminderPermission(this._ref);

  static const _asked = 'settings.reminderAsked';

  final Ref _ref;

  /// Asks the first time only, and not at all if reminders are switched off.
  Future<void> askOnce() async {
    final prefs = _ref.read(sharedPreferencesProvider);
    if (!_ref.read(settingsProvider).reminders || (prefs.getBool(_asked) ?? false)) return;
    await prefs.setBool(_asked, true);
    await _ref.read(notificationServiceProvider).requestPermission();
  }

  /// Switches reminders on or off; returns false if the phone does not allow them.
  Future<bool> setReminders(bool on) async {
    final settings = _ref.read(settingsProvider.notifier);
    if (on && !await _ref.read(notificationServiceProvider).requestPermission()) {
      settings.setReminders(false);
      return false;
    }
    settings.setReminders(on);
    return true;
  }
}
