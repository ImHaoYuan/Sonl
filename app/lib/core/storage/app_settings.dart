import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 应用级偏好设置：提示音开关与主题模式（system / light / dark）。
@immutable
class AppSettings {
  const AppSettings({
    this.soundEnabled = true,
    this.themeMode = ThemeMode.system,
  });

  final bool soundEnabled;
  final ThemeMode themeMode;

  static ThemeMode themeModeFromName(String? name) {
    return switch (name) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static String themeModeName(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }

  AppSettings copyWith({bool? soundEnabled, ThemeMode? themeMode}) {
    return AppSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AppSettings &&
        other.soundEnabled == soundEnabled &&
        other.themeMode == themeMode;
  }

  @override
  int get hashCode => Object.hash(soundEnabled, themeMode);
}

/// 偏好设置持久化抽象，测试时可替换为内存实现。
abstract interface class AppSettingsStore {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

class SharedPreferencesAppSettingsStore implements AppSettingsStore {
  static const String soundKey = 'sonl_sound_enabled';
  static const String themeKey = 'sonl_theme_mode';

  @override
  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      soundEnabled: prefs.getBool(soundKey) ?? true,
      themeMode: AppSettings.themeModeFromName(prefs.getString(themeKey)),
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(soundKey, settings.soundEnabled);
    await prefs.setString(themeKey, AppSettings.themeModeName(settings.themeMode));
  }
}

final appSettingsStoreProvider = Provider<AppSettingsStore>(
  (ref) => SharedPreferencesAppSettingsStore(),
);

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

/// 全局偏好：启动时异步恢复，用户修改后立即生效并持久化。
class AppSettingsController extends Notifier<AppSettings> {
  bool _changedByUser = false;

  @override
  AppSettings build() {
    unawaited(_load());
    return const AppSettings();
  }

  Future<void> _load() async {
    try {
      final loaded = await ref.read(appSettingsStoreProvider).load();
      if (!_changedByUser) state = loaded;
    } catch (_) {
      // 读取失败时保留默认值，不影响启动。
    }
  }

  Future<void> setSoundEnabled(bool enabled) async {
    if (state.soundEnabled == enabled) return;
    _changedByUser = true;
    final next = state.copyWith(soundEnabled: enabled);
    state = next;
    await _persist(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) return;
    _changedByUser = true;
    final next = state.copyWith(themeMode: mode);
    state = next;
    await _persist(next);
  }

  Future<void> _persist(AppSettings settings) async {
    try {
      await ref.read(appSettingsStoreProvider).save(settings);
    } catch (_) {
      // 持久化失败时本次会话内仍然生效。
    }
  }
}
