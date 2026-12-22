import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sonl/app.dart';
import 'package:sonl/core/widgets/unread_badge.dart';
import 'package:sonl/data/models/conversation.dart';
import 'package:sonl/data/models/friend_accept_result.dart';
import 'package:sonl/data/models/friend_request.dart';
import 'package:sonl/data/models/message.dart';
import 'package:sonl/data/models/user.dart';
import 'package:sonl/data/models/user_search_item.dart';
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

const User _friendOnline = User(
  id: 'usr_2',
  username: 'demo2',
  nickname: '云朵二号',
  online: true,
  createdAt: 1,
);

const User _friendOffline = User(
  id: 'usr_3',
  username: 'demo3',
  nickname: '云朵三号',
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

class _FakeFriendRepository implements FriendRepository {
  @override
  Future<List<User>> getFriends() async {
    return <User>[_friendOnline, _friendOffline];
  }

  @override
  Future<FriendRequests> getRequests() async {
    return const FriendRequests(
      incoming: <FriendRequest>[],
      outgoing: <FriendRequest>[],
    );
  }

  @override
  Future<void> deleteFriend(String userId) async {}

  @override
  Future<FriendAcceptResult> acceptRequest(String requestId) async {
    throw UnimplementedError();
  }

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
  _FakeConversationRepository({
    this.conversations = const <Conversation>[],
    this.groups = const <Conversation>[],
  });

  final List<Conversation> conversations;
  final List<Conversation> groups;

  @override
  Future<List<Conversation>> getConversations() async => conversations;

  @override
  Future<List<Conversation>> getGroups() async => groups;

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

Conversation _single({
  required String id,
  required String name,
  required int lastMsgAt,
  int unread = 0,
  String? preview,
}) {
  return Conversation(
    id: id,
    type: ConversationType.single,
    memberIds: <String>[_me.id, 'usr_peer'],
    members: const <User>[],
    peer: User(id: 'usr_peer', username: name, nickname: name, createdAt: 1),
    lastMessage: preview == null
        ? null
        : Message(
            id: 'msg_$id',
            convId: id,
            senderId: 'usr_peer',
            seq: 1,
            type: MessageType.text,
            content: preview,
            createdAt: lastMsgAt,
          ),
    lastSeq: 1,
    unread: unread,
    lastMsgAt: lastMsgAt,
    createdAt: 1,
  );
}

Conversation _group() {
  return Conversation(
    id: 'conv_group',
    type: ConversationType.group,
    name: '周末小分队',
    memberIds: const <String>['usr_me', 'usr_2', 'usr_3'],
    members: const <User>[_me, _friendOnline, _friendOffline],
    lastSeq: 0,
    unread: 0,
    lastMsgAt: 1,
    createdAt: 1,
  );
}

Widget _appWith({
  required List<Conversation> conversations,
  List<Conversation> groups = const <Conversation>[],
}) {
  return ProviderScope(
    overrides: [
      userRepositoryProvider.overrideWithValue(_FakeUserRepository()),
      friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
      conversationRepositoryProvider.overrideWithValue(
        _FakeConversationRepository(
          conversations: conversations,
          groups: groups,
        ),
      ),
    ],
    child: const SonlApp(),
  );
}

void main() {
  testWidgets('会话列表按最后消息时间倒序并显示未读角标', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
    });

    await tester.pumpWidget(
      _appWith(
        conversations: <Conversation>[
          _single(id: 'conv_old', name: '旧会话', lastMsgAt: 1000, preview: '旧消息'),
          _single(
            id: 'conv_new',
            name: '新会话',
            lastMsgAt: 2000,
            unread: 2,
            preview: '新消息',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('旧会话'), findsOneWidget);
    expect(find.text('新会话'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('新会话')).dy,
      lessThan(tester.getTopLeft(find.text('旧会话')).dy),
    );
    expect(find.byType(UnreadBadge), findsOneWidget);
    expect(find.text('2'), findsWidgets);
  });

  testWidgets('好友列表显示在线状态并可进入聊天占位页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
    });

    await tester.pumpWidget(_appWith(conversations: <Conversation>[]));
    await tester.pumpAndSettle();

    await tester.tap(find.text('联系人'));
    await tester.pumpAndSettle();

    expect(find.text('云朵二号'), findsOneWidget);
    expect(find.text('云朵三号'), findsOneWidget);
    expect(find.text('在线'), findsOneWidget);
    expect(find.text('离线'), findsOneWidget);

    await tester.tap(find.text('云朵二号'));
    await tester.pumpAndSettle();

    expect(find.text('聊天页由 C 接入'), findsOneWidget);
  });

  testWidgets('群聊列表显示群名与成员数', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 'jwt',
    });

    await tester.pumpWidget(
      _appWith(
        conversations: <Conversation>[],
        groups: <Conversation>[_group()],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('群聊'));
    await tester.pumpAndSettle();

    expect(find.text('周末小分队'), findsOneWidget);
    expect(find.text('3 位成员'), findsOneWidget);
  });
}
