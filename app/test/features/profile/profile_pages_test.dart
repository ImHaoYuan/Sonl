import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sonl/core/network/error_mapper.dart';
import 'package:sonl/core/providers.dart';
import 'package:sonl/core/storage/token_store.dart';
import 'package:sonl/core/theme/app_theme.dart';
import 'package:sonl/core/widgets/user_avatar.dart';
import 'package:sonl/core/ws/ws_client.dart';
import 'package:sonl/data/models/user.dart';
import 'package:sonl/data/repositories/auth_repository.dart';
import 'package:sonl/data/repositories/user_repository.dart';
import 'package:sonl/features/auth/auth_controller.dart';
import 'package:sonl/features/profile/edit_profile_page.dart';
import 'package:sonl/features/profile/profile_page.dart';

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository(this.user);

  User user;
  ApiException? getMeError;
  final List<({String? nickname, String? avatar, String? bio})> updates = [];

  @override
  Future<User> getMe() async {
    if (getMeError != null) throw getMeError!;
    return user;
  }

  @override
  Future<User> updateMe({String? nickname, String? avatar, String? bio}) async {
    updates.add((nickname: nickname, avatar: avatar, bio: bio));
    user = User(
      id: user.id,
      username: user.username,
      nickname: nickname ?? user.nickname,
      avatar: avatar,
      bio: bio,
      createdAt: user.createdAt,
    );
    return user;
  }

  @override
  Future<List<UserSearchItem>> searchUsers(String query) async => const [];
}

class _NoopWsClient extends WsClient {
  _NoopWsClient()
    : super(wsUrl: 'ws://localhost/ws', tokenProvider: () async => null);

  @override
  Future<void> connect() async {}

  @override
  void disconnect() {}
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this.user);

  final User user;

  @override
  Future<AuthSession> login({
    required String username,
    required String password,
  }) async => AuthSession(token: 'token-1', user: user);

  @override
  Future<AuthSession> register({
    required String username,
    required String password,
    required String nickname,
  }) async => AuthSession(token: 'token-1', user: user);
}

Widget _wrap(Widget child, {UserRepository? userRepository}) {
  return ProviderScope(
    overrides: [
      if (userRepository != null)
        userRepositoryProvider.overrideWithValue(userRepository),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    ),
  );
}

Future<ProviderContainer> _loggedInContainer(
  User user,
  _FakeUserRepository repo,
) async {
  final container = ProviderContainer(
    overrides: [
      tokenStoreProvider.overrideWithValue(InMemoryTokenStore()),
      authRepositoryProvider.overrideWithValue(_FakeAuthRepository(user)),
      userRepositoryProvider.overrideWithValue(repo),
      wsClientProvider.overrideWithValue(_NoopWsClient()),
    ],
  );
  await container
      .read(authControllerProvider.notifier)
      .login('demo1', '123456');
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('个人页展示资料，下拉刷新同步最新信息', (tester) async {
    final repo = _FakeUserRepository(
      const User(
        id: 'usr_me',
        username: 'demo1',
        nickname: '云朵一号',
        avatar: 'avatar_01',
        bio: '今天也要开心聊天',
        createdAt: 1,
      ),
    );
    await tester.pumpWidget(
      _wrap(const ProfilePage(), userRepository: repo),
    );
    await tester.pumpAndSettle();

    expect(find.text('云朵一号'), findsOneWidget);
    expect(find.text('@demo1'), findsOneWidget);
    expect(find.text('今天也要开心聊天'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-edit')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-settings')), findsOneWidget);

    repo.user = repo.user.copyWith(nickname: '刷新后的昵称');
    await tester.fling(find.byType(ListView), const Offset(0, 320), 1000);
    await tester.pumpAndSettle();

    expect(find.text('刷新后的昵称'), findsOneWidget);
  });

  testWidgets('个人页加载失败展示错误态并可重试', (tester) async {
    final repo = _FakeUserRepository(
      const User(
        id: 'usr_me',
        username: 'demo1',
        nickname: '云朵一号',
        createdAt: 1,
      ),
    )..getMeError = const ApiException(
        code: 'INTERNAL_ERROR',
        message: '服务暂不可用',
        statusCode: 500,
      );
    await tester.pumpWidget(
      _wrap(const ProfilePage(), userRepository: repo),
    );
    await tester.pumpAndSettle();
    expect(find.text('服务暂不可用'), findsOneWidget);

    repo.getMeError = null;
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();
    expect(find.text('云朵一号'), findsOneWidget);
  });

  testWidgets('编辑资料校验昵称、保存并同步登录态', (tester) async {
    const initial = User(
      id: 'usr_me',
      username: 'demo1',
      nickname: '旧昵称',
      avatar: 'avatar_01',
      bio: '旧签名',
      createdAt: 1,
    );
    final repo = _FakeUserRepository(initial);
    final container = await _loggedInContainer(initial, repo);
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/profile',
      routes: [
        GoRoute(
          path: '/profile',
          builder: (context, _) => Scaffold(
            body: Center(
              child: Consumer(
                builder: (context, ref, _) => Text(
                  '同步昵称：${ref.watch(authControllerProvider).user?.nickname}',
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/profile/edit',
          builder: (_, _) => const EditProfilePage(),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    router.push('/profile/edit').ignore();
    await tester.pumpAndSettle();

    expect(find.text('旧昵称'), findsOneWidget);
    expect(find.text('旧签名'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('edit-nickname')), '   ');
    await tester.ensureVisible(find.byKey(const ValueKey('edit-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('edit-save')));
    await tester.pumpAndSettle();
    expect(find.text('请输入昵称'), findsOneWidget);
    expect(repo.updates, isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('edit-nickname')),
      '云朵新昵称',
    );
    await tester.enterText(find.byKey(const ValueKey('edit-bio')), '新的个性签名');
    await tester.tap(find.byKey(const ValueKey('edit-avatar-avatar_03')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('edit-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('edit-save')));
    await tester.pumpAndSettle();

    expect(repo.updates.single.nickname, '云朵新昵称');
    expect(repo.updates.single.bio, '新的个性签名');
    expect(repo.updates.single.avatar, 'avatar_03');
    expect(container.read(authControllerProvider).user?.nickname, '云朵新昵称');
    expect(find.text('同步昵称：云朵新昵称'), findsOneWidget);
  });

  test('内置头像标识可区分且越界返回 null', () {
    expect(builtinAvatarIndex('avatar_01'), 0);
    expect(builtinAvatarIndex('avatar_06'), 5);
    expect(builtinAvatarIndex('avatar_07'), isNull);
    expect(builtinAvatarIndex('https://example.com/a.png'), isNull);
    expect(builtinAvatarIndex(null), isNull);
  });
}
