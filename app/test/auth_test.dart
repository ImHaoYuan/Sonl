import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sonl/app.dart';
import 'package:sonl/core/network/error_mapper.dart';
import 'package:sonl/data/models/auth_session.dart';
import 'package:sonl/data/models/conversation.dart';
import 'package:sonl/data/models/message.dart';
import 'package:sonl/data/models/user.dart';
import 'package:sonl/data/models/user_search_item.dart';
import 'package:sonl/data/repositories/auth_repository.dart';
import 'package:sonl/data/repositories/conversation_repository.dart';
import 'package:sonl/data/repositories/repository_providers.dart';
import 'package:sonl/data/repositories/user_repository.dart';

const User _user = User(
  id: 'usr_1',
  username: 'demo1',
  nickname: '云朵一号',
  createdAt: 1,
);

const AuthSession _session = AuthSession(token: 'jwt', user: _user);

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.error});

  final AppException? error;

  @override
  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final AppException? failure = error;
    if (failure != null) {
      throw failure;
    }
    return _session;
  }

  @override
  Future<AuthSession> register({
    required String username,
    required String password,
    required String nickname,
  }) async {
    final AppException? failure = error;
    if (failure != null) {
      throw failure;
    }
    return _session;
  }
}

class _FakeUserRepository implements UserRepository {
  @override
  Future<User> getMe() async => _user;

  @override
  Future<User> updateMe({String? nickname, String? avatar, String? bio}) async {
    return _user;
  }

  @override
  Future<List<UserSearchItem>> searchUsers(String keyword) async {
    return <UserSearchItem>[];
  }
}

class _FakeConversationRepository implements ConversationRepository {
  @override
  Future<List<Conversation>> getConversations() async {
    return <Conversation>[];
  }

  @override
  Future<List<Conversation>> getGroups() async {
    return <Conversation>[];
  }

  @override
  Future<Conversation> create({
    required ConversationType type,
    required List<String> memberIds,
    String? name,
  }) async {
    return Conversation(
      id: 'conv_new',
      type: type,
      name: name,
      memberIds: memberIds,
      members: const <User>[],
      lastSeq: 0,
      unread: 0,
      lastMsgAt: 1,
      createdAt: 1,
    );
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

Widget _app({AppException? loginError}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        _FakeAuthRepository(error: loginError),
      ),
      userRepositoryProvider.overrideWithValue(_FakeUserRepository()),
      conversationRepositoryProvider.overrideWithValue(
        _FakeConversationRepository(),
      ),
    ],
    child: const SonlApp(),
  );
}

void main() {
  testWidgets('有 Token 时自动登录进入消息页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
    });

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('消息'), findsWidgets);
    expect(find.text('还没有会话'), findsOneWidget);
  });

  testWidgets('无 Token 时进入登录页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('还没有账号？去注册'), findsOneWidget);
  });

  testWidgets('登录成功保存 Token 并进入消息页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'demo1');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('登录'));
    await tester.pumpAndSettle();

    expect(find.text('还没有会话'), findsOneWidget);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('sonl.token'), 'jwt');
  });

  testWidgets('错误口令在表单内提示', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(
      _app(
        loginError: const AppException(
          code: AppErrorCode.authBadCredential,
          message: '账号或口令错误',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'demo1');
    await tester.enterText(find.byType(TextFormField).at(1), 'bad123');
    await tester.tap(find.text('登录'));
    await tester.pumpAndSettle();

    expect(find.text('账号或口令错误'), findsOneWidget);
    expect(find.text('还没有账号？去注册'), findsOneWidget);
  });

  testWidgets('注册成功保存 Token 并进入消息页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('还没有账号？去注册'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'demo1');
    await tester.enterText(find.byType(TextFormField).at(1), '小明');
    await tester.enterText(find.byType(TextFormField).at(2), '123456');
    await tester.enterText(find.byType(TextFormField).at(3), '123456');
    await tester.tap(find.text('注册'));
    await tester.pumpAndSettle();

    expect(find.text('还没有会话'), findsOneWidget);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('sonl.token'), 'jwt');
  });

  testWidgets('退出登录清除 Token 并回到登录页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
    });

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    expect(find.text('退出登录'), findsOneWidget);

    await tester.tap(find.text('退出登录'));
    await tester.pumpAndSettle();

    expect(find.text('还没有账号？去注册'), findsOneWidget);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('sonl.token'), isNull);
  });
}
