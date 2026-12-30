import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers.dart';

class AppSettings {
  const AppSettings({
    required this.themeIndex,
    required this.languageCode,
    required this.sound,
    required this.vibration,
    required this.pathGuides,
    required this.reminders,
    required this.seenIntro,
  });

  final int themeIndex;

  /// 'en' or 'gu'.
  final String languageCode;
  final bool sound;
  final bool vibration;
  final bool pathGuides;

  /// A daily evening reminder for the daily puzzle.
  final bool reminders;

  /// Whether the how-to-play intro has been shown.
  final bool seenIntro;
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Player preferences, saved on the phone.
class SettingsController extends Notifier<AppSettings> {
  static const _theme = 'settings.theme';
  static const _language = 'settings.language';
  static const _sound = 'settings.sound';
  static const _vibration = 'settings.vibration';
  static const _pathGuides = 'settings.pathGuides';
  static const _reminders = 'settings.reminders';
  static const _seenIntro = 'settings.seenIntro';

  @override
  AppSettings build() => _read(ref.watch(sharedPreferencesProvider));

  AppSettings _read(SharedPreferences prefs) {
    final device = PlatformDispatcher.instance;
    return AppSettings(
      themeIndex: prefs.getInt(_theme) ?? 0,
      languageCode: prefs.getString(_language) ?? (device.locale.languageCode == 'gu' ? 'gu' : 'en'),
      sound: prefs.getBool(_sound) ?? true,
      vibration: prefs.getBool(_vibration) ?? true,
      pathGuides: prefs.getBool(_pathGuides) ?? false,
      reminders: prefs.getBool(_reminders) ?? true,
      seenIntro: prefs.getBool(_seenIntro) ?? false,
    );
  }

  void setTheme(int index) => _save((prefs) => prefs.setInt(_theme, index));

  void setLanguage(String code) => _save((prefs) => prefs.setString(_language, code));

  void setSound(bool on) => _setFlag(_sound, on);

  void setVibration(bool on) => _setFlag(_vibration, on);

  void setPathGuides(bool on) => _setFlag(_pathGuides, on);

  void setReminders(bool on) => _setFlag(_reminders, on);

  void markIntroSeen() => _setFlag(_seenIntro, true);

  void _setFlag(String key, bool on) => _save((prefs) => prefs.setBool(key, on));

  /// SharedPreferences updates its cache at once (the disk write follows), so the new state can be read straight back.
  void _save(void Function(SharedPreferences prefs) write) {
    final prefs = ref.read(sharedPreferencesProvider);
    write(prefs);
    state = _read(prefs);
  }
}
