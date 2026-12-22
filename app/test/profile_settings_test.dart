import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sonl/app.dart';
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

class _MutableUserRepository implements UserRepository {
  User user = _me;
  int updateCalls = 0;

  @override
  Future<User> getMe() async => user;

  @override
  Future<User> updateMe({String? nickname, String? avatar, String? bio}) async {
    updateCalls++;
    user = User(
      id: user.id,
      username: user.username,
      nickname: nickname ?? user.nickname,
      avatar: avatar ?? user.avatar,
      bio: bio ?? user.bio,
      online: user.online,
      lastSeenAt: user.lastSeenAt,
      createdAt: user.createdAt,
    );
    return user;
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

Widget _app(_MutableUserRepository userRepository) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      userRepositoryProvider.overrideWithValue(userRepository),
      conversationRepositoryProvider.overrideWithValue(
        _FakeConversationRepository(),
      ),
      friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
    ],
    child: const SonlApp(),
  );
}

void main() {
  testWidgets('编辑资料保存后我的页同步昵称与签名', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
    });
    final _MutableUserRepository userRepository = _MutableUserRepository();

    await tester.pumpWidget(_app(userRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('编辑资料'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '新昵称');
    await tester.enterText(find.byType(TextFormField).at(1), '新签名');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(userRepository.updateCalls, 1);
    expect(find.text('新昵称'), findsOneWidget);
    expect(find.text('新签名'), findsOneWidget);
  });

  testWidgets('设置页切换主题与提示音并持久化', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
    });

    await tester.pumpWidget(_app(_MutableUserRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();

    MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);

    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();

    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('sonl.settings.themeMode'), 'dark');

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(prefs.getBool('sonl.settings.sound'), isFalse);
  });
}
