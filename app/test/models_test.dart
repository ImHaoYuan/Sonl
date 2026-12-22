import 'package:flutter_test/flutter_test.dart';
import 'package:sonl/data/models/auth_session.dart';
import 'package:sonl/data/models/conversation.dart';
import 'package:sonl/data/models/friend_accept_result.dart';
import 'package:sonl/data/models/friend_request.dart';
import 'package:sonl/data/models/message.dart';
import 'package:sonl/data/models/user.dart';
import 'package:sonl/data/models/user_search_item.dart';

void main() {
  test('User / AuthSession 解析协议样例', () {
    final User user = User.fromJson(<String, dynamic>{
      'id': 'usr_5f1c2a9b7d3e4f60',
      'username': 'demo1',
      'nickname': '云朵一号',
      'avatar': 'avatar_01',
      'bio': null,
      'online': true,
      'lastSeenAt': 1766300000000,
      'createdAt': 1766200000000,
    });

    expect(user.nickname, '云朵一号');
    expect(user.online, isTrue);
    expect(user.bio, isNull);

    final AuthSession session = AuthSession.fromJson(<String, dynamic>{
      'token': 'jwt',
      'user': <String, dynamic>{
        'id': 'usr_1',
        'username': 'demo1',
        'nickname': '云朵一号',
        'createdAt': 1,
      },
    });

    expect(session.token, 'jwt');
    expect(session.user.id, 'usr_1');
  });

  test('Message / Conversation 解析协议样例', () {
    final Message message = Message.fromJson(<String, dynamic>{
      'id': 'msg_1',
      'convId': 'conv_1',
      'senderId': 'usr_1',
      'seq': 12,
      'type': 'text',
      'content': '你好',
      'clientMsgId': 'uuid',
      'createdAt': 1766300001234,
    });

    expect(message.seq, 12);
    expect(message.type, MessageType.text);

    final Conversation group = Conversation.fromJson(<String, dynamic>{
      'id': 'conv_1',
      'type': 'group',
      'name': '周末小分队',
      'avatar': null,
      'ownerId': 'usr_1',
      'memberIds': <String>['usr_1', 'usr_2'],
      'members': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'usr_1',
          'username': 'demo1',
          'nickname': '云朵一号',
          'createdAt': 1,
        },
      ],
      'peer': null,
      'lastMessage': <String, dynamic>{
        'id': 'msg_1',
        'convId': 'conv_1',
        'senderId': 'usr_1',
        'seq': 12,
        'type': 'text',
        'content': '你好',
        'createdAt': 1,
      },
      'lastSeq': 12,
      'unread': 3,
      'lastMsgAt': 1766300001234,
      'createdAt': 1766290000000,
    });

    expect(group.type, ConversationType.group);
    expect(group.displayName, '周末小分队');
    expect(group.members, hasLength(1));
    expect(group.lastMessage?.content, '你好');
    expect(group.unread, 3);

    final Conversation single = Conversation.fromJson(<String, dynamic>{
      'id': 'conv_2',
      'type': 'single',
      'name': null,
      'memberIds': <String>['usr_1', 'usr_2'],
      'members': <Map<String, dynamic>>[],
      'peer': <String, dynamic>{
        'id': 'usr_2',
        'username': 'demo2',
        'nickname': '云朵二号',
        'createdAt': 1,
      },
      'lastMessage': null,
      'lastSeq': 0,
      'unread': 0,
      'lastMsgAt': 1,
      'createdAt': 1,
    });

    expect(single.type, ConversationType.single);
    expect(single.displayName, '云朵二号');
    expect(single.lastMessage, isNull);
  });

  test('FriendRequest / UserSearchItem 解析协议样例', () {
    final FriendRequest request = FriendRequest.fromJson(<String, dynamic>{
      'id': 'fr_1',
      'fromId': 'usr_1',
      'toId': 'usr_2',
      'status': 'pending',
      'message': '我是隔壁的小明',
      'createdAt': 1766300000000,
      'fromUser': <String, dynamic>{
        'id': 'usr_1',
        'username': 'demo1',
        'nickname': '云朵一号',
        'createdAt': 1,
      },
      'toUser': <String, dynamic>{
        'id': 'usr_2',
        'username': 'demo2',
        'nickname': '云朵二号',
        'createdAt': 1,
      },
    });

    expect(request.status, FriendRequestStatus.pending);
    expect(request.fromUser?.nickname, '云朵一号');
    expect(request.message, '我是隔壁的小明');

    final FriendRequests requests = FriendRequests.fromJson(<String, dynamic>{
      'incoming': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'fr_1',
          'fromId': 'usr_1',
          'toId': 'usr_2',
          'status': 'pending',
          'createdAt': 1,
        },
      ],
      'outgoing': <Map<String, dynamic>>[],
    });

    expect(requests.incoming, hasLength(1));
    expect(requests.outgoing, isEmpty);

    final UserSearchItem item = UserSearchItem.fromJson(<String, dynamic>{
      'id': 'usr_2',
      'username': 'demo2',
      'nickname': '云朵二号',
      'createdAt': 1,
      'isFriend': true,
    });

    expect(item.user.username, 'demo2');
    expect(item.isFriend, isTrue);
  });

  test('FriendAcceptResult 解析同意结果', () {
    final FriendAcceptResult result = FriendAcceptResult.fromJson(
      <String, dynamic>{
        'friend': <String, dynamic>{
          'id': 'usr_2',
          'username': 'demo2',
          'nickname': '云朵二号',
          'createdAt': 1,
        },
        'conversation': <String, dynamic>{
          'id': 'conv_2',
          'type': 'single',
          'memberIds': <String>['usr_1', 'usr_2'],
          'members': <Map<String, dynamic>>[],
          'peer': null,
          'lastMessage': null,
          'lastSeq': 0,
          'unread': 0,
          'lastMsgAt': 1,
          'createdAt': 1,
        },
      },
    );

    expect(result.friend.nickname, '云朵二号');
    expect(result.conversation.id, 'conv_2');
  });
}
