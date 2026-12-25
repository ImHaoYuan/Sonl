import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sonl/app.dart';
import 'package:sonl/core/notifications/local_notifier.dart';
import 'package:sonl/core/providers.dart';
import 'package:sonl/core/storage/app_settings.dart';
import 'package:sonl/core/storage/token_store.dart';
import 'package:sonl/core/theme/app_theme.dart';
import 'package:sonl/core/ws/ws_client.dart';
import 'package:sonl/features/settings/settings_page.dart';

import '../../support/fakes.dart';

class _NoopWsClient extends WsClient {
  _NoopWsClient()
    : super(wsUrl: 'ws://localhost/ws', tokenProvider: () async => null);

  @override
  Future<void> connect() async {}

  @override
  void disconnect() {}
}

Widget _settingsApp({
  LocalNotificationBackend? backend,
  ProviderContainer? container,
}) {
  final child = MaterialApp(
    theme: AppTheme.light(),
    home: const SettingsPage(),
  );
  if (container != null) {
    return UncontrolledProviderScope(container: container, child: child);
  }
  return ProviderScope(
    overrides: [
      if (backend != null)
        localNotifierProvider.overrideWithValue(LocalNotifier(backend)),
    ],
    child: child,
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('设置页持久化提示音与深色模式', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(_settingsApp(container: container));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('settings-sound')));
    await tester.pumpAndSettle();
    expect(container.read(appSettingsProvider).soundEnabled, isFalse);

    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();
    expect(container.read(appSettingsProvider).themeMode, ThemeMode.dark);

    final stored = await SharedPreferencesAppSettingsStore().load();
    expect(stored.soundEnabled, isFalse);
    expect(stored.themeMode, ThemeMode.dark);

    // 新会话读取持久化值。
    final restored = ProviderContainer();
    addTearDown(restored.dispose);
    await tester.runAsync(() async {
      restored.read(appSettingsProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    expect(restored.read(appSettingsProvider).soundEnabled, isFalse);
    expect(restored.read(appSettingsProvider).themeMode, ThemeMode.dark);
  });

  testWidgets('设置页通知权限与关于弹窗', (tester) async {
    final backend = MockLocalNotificationBackend(grantPermission: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localNotifierProvider.overrideWithValue(LocalNotifier(backend)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('settings-notifications')));
    await tester.pumpAndSettle();
    expect(find.text('通知权限已开启'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-about')));
    await tester.pumpAndSettle();
    expect(find.text('关于 Sonl'), findsOneWidget);
    expect(find.textContaining('SW1005'), findsOneWidget);
  });

  testWidgets('应用切换深色模式并在设置页退出后不可回退', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStoreProvider.overrideWithValue(InMemoryTokenStore('saved')),
          userRepositoryProvider.overrideWithValue(FakeUserRepository()),
          friendRepositoryProvider.overrideWithValue(FakeFriendRepository()),
          conversationRepositoryProvider.overrideWithValue(
            FakeConversationRepository(),
          ),
          wsClientProvider.overrideWithValue(_NoopWsClient()),
        ],
        child: const SonlApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('profile-settings')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-settings')));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsOneWidget);

    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();
    final settingsContext = tester.element(find.text('关于'));
    expect(Theme.of(settingsContext).brightness, Brightness.dark);

    await tester.tap(find.byKey(const ValueKey('settings-logout')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login-submit')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('login-submit')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
