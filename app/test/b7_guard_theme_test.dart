import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sonl/app.dart';
import 'package:sonl/core/network/error_mapper.dart';
import 'package:sonl/core/router/app_router.dart';
import 'package:sonl/core/theme/app_theme.dart';
import 'package:sonl/data/models/auth_session.dart';
import 'package:sonl/data/models/conversation.dart';
import 'package:sonl/data/models/friend_accept_result.dart';
import 'package:sonl/data/models/friend_request.dart';
import 'package:sonl/data/models/message.dart';
import 'package:sonl/data/models/user.dart';
import 'package:sonl/data/models/user_search_item.dart';
import 'package:sonl/data/repositories/auth_repository.dart';
import 'package:sonl/data/repositories/conversation_repository.dart';
import 'package:sonl/data/repositories/friend_repository.dart';
import 'package:sonl/data/repositories/repository_providers.dart';
import 'package:sonl/data/repositories/user_repository.dart';

const User _me = User(
  id: 'usr_me',
  username: 'demo1',
  nickname: '云朵一号',
  createdAt: 1,
);

class _FakeUserRepository implements UserRepository {
  @override
  Future<User> getMe() async => _me;

  @override
  Future<User> updateMe({String? nickname, String? avatar, String? bio}) async {
    return _me;
  }

  @override
  Future<List<UserSearchItem>> searchUsers(String keyword) async {
    return <UserSearchItem>[];
  }
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    return const AuthSession(token: 'jwt', user: _me);
  }

  @override
  Future<AuthSession> register({
    required String username,
    required String password,
    required String nickname,
  }) async {
    return const AuthSession(token: 'jwt', user: _me);
  }
}

class _FakeFriendRepository implements FriendRepository {
  @override
  Future<List<User>> getFriends() async => <User>[];

  @override
  Future<FriendRequests> getRequests() async {
    return const FriendRequests(
      incoming: <FriendRequest>[],
      outgoing: <FriendRequest>[],
    );
  }

  @override
  Future<FriendAcceptResult> acceptRequest(String requestId) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteFriend(String userId) async {}

  @override
  Future<void> rejectRequest(String requestId) async {}

  @override
  Future<FriendRequest> sendRequest({
    required String toUserId,
    String? message,
  }) async {
    throw UnimplementedError();
  }
}

class _FakeConversationRepository implements ConversationRepository {
  _FakeConversationRepository({this.fail = false});

  final bool fail;

  @override
  Future<List<Conversation>> getConversations() async {
    if (fail) {
      throw const AppException(
        code: AppErrorCode.network,
        message: '网络连接失败，请检查网络或服务器地址',
      );
    }
    return <Conversation>[];
  }

  @override
  Future<List<Conversation>> getGroups() async => <Conversation>[];

  @override
  Future<Conversation> create({
    required ConversationType type,
    required List<String> memberIds,
    String? name,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<List<Message>> getMessages(
    String conversationId, {
    int? beforeSeq,
    int? afterSeq,
    int limit = 30,
  }) async {
    return <Message>[];
  }

  @override
  Future<Conversation> addMembers(
    String conversationId,
    List<String> userIds,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<void> removeMember(String conversationId, String userId) async {}

  @override
  Future<void> markRead(String conversationId, int seq) async {}
}

Widget _app({bool fail = false}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      userRepositoryProvider.overrideWithValue(_FakeUserRepository()),
      friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
      conversationRepositoryProvider.overrideWithValue(
        _FakeConversationRepository(fail: fail),
      ),
    ],
    child: const SonlApp(),
  );
}

ProviderContainer _containerOf(WidgetTester tester) {
  return ProviderScope.containerOf(
    tester.element(find.byType(SonlApp)),
    listen: false,
  );
}

void main() {
  testWidgets('未登录访问深链跳转登录页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    _containerOf(tester).read(routerProvider).go('/settings');
    await tester.pumpAndSettle();

    expect(find.text('还没有账号？去注册'), findsOneWidget);
  });

  testWidgets('已登录访问登录页被送回消息页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
    });

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    _containerOf(tester).read(routerProvider).go('/login');
    await tester.pumpAndSettle();

    expect(find.text('还没有会话'), findsOneWidget);
    expect(find.text('还没有账号？去注册'), findsNothing);
  });

  testWidgets('401 事件清除登录态并回到登录页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
    });

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.text('还没有会话'), findsOneWidget);

    _containerOf(tester).read(sessionEventsProvider).notifyUnauthorized();
    await tester.pumpAndSettle();

    expect(find.text('还没有账号？去注册'), findsOneWidget);
  });

  testWidgets('会话列表加载失败显示错误态并可重试', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
    });

    await tester.pumpWidget(_app(fail: true));
    await tester.pumpAndSettle();

    expect(find.text('会话加载失败'), findsOneWidget);
    expect(find.text('网络连接失败，请检查网络或服务器地址'), findsOneWidget);

    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();
    expect(find.text('会话加载失败'), findsOneWidget);
  });

  test('深色主题正文对比度达标', () {
    final AppTokens tokens = AppTheme.dark().extension<AppTokens>()!;

    double ratio(Color a, Color b) {
      final double l1 = a.computeLuminance();
      final double l2 = b.computeLuminance();
      final double brighter = l1 > l2 ? l1 : l2;
      final double darker = l1 > l2 ? l2 : l1;
      return (brighter + 0.05) / (darker + 0.05);
    }

    expect(
      ratio(tokens.textPrimary, tokens.background),
      greaterThanOrEqualTo(4.5),
    );
    expect(ratio(tokens.textPrimary, tokens.card), greaterThanOrEqualTo(4.5));
    expect(
      ratio(tokens.textSecondary, tokens.background),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('深色模式设置生效并渲染消息页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
      'sonl.settings.themeMode': 'dark',
    });

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.themeMode, ThemeMode.dark);
    expect(find.text('还没有会话'), findsOneWidget);
  });
}
