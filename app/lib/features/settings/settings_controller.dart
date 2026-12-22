import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 应用设置：提示音开关与主题模式。
class AppSettings {
  const AppSettings({
    this.soundEnabled = true,
    this.themeMode = ThemeMode.system,
  });

  final bool soundEnabled;
  final ThemeMode themeMode;

  AppSettings copyWith({bool? soundEnabled, ThemeMode? themeMode}) {
    return AppSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

/// 设置读写：落 shared_preferences，设置页与主题装配共用。
class SettingsController extends AsyncNotifier<AppSettings> {
  static const String _soundKey = 'sonl.settings.sound';
  static const String _themeKey = 'sonl.settings.themeMode';

  @override
  Future<AppSettings> build() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return AppSettings(
      soundEnabled: prefs.getBool(_soundKey) ?? true,
      themeMode: _parseThemeMode(prefs.getString(_themeKey)),
    );
  }

  Future<void> setSoundEnabled(bool value) async {
    final AppSettings current = state.value ?? const AppSettings();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, value);
    state = AsyncData<AppSettings>(current.copyWith(soundEnabled: value));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final AppSettings current = state.value ?? const AppSettings();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
    state = AsyncData<AppSettings>(current.copyWith(themeMode: mode));
  }

  ThemeMode _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

final AsyncNotifierProvider<SettingsController, AppSettings>
settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
      SettingsController.new,
    );
