import 'message.dart';
import 'user.dart';

/// 会话类型，与协议 `type` 一致。
enum ConversationType { single, group }

/// 会话实体，对应协议 `Conversation`。
class Conversation {
  const Conversation({
    required this.id,
    required this.type,
    required this.memberIds,
    required this.members,
    required this.lastSeq,
    required this.unread,
    required this.lastMsgAt,
    required this.createdAt,
    this.name,
    this.avatar,
    this.ownerId,
    this.peer,
    this.lastMessage,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final List<dynamic> memberIdsJson =
        json['memberIds'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> membersJson =
        json['members'] as List<dynamic>? ?? const <dynamic>[];
    final Map<String, dynamic>? peerJson =
        json['peer'] as Map<String, dynamic>?;
    final Map<String, dynamic>? lastMessageJson =
        json['lastMessage'] as Map<String, dynamic>?;

    return Conversation(
      id: json['id'] as String,
      type: json['type'] == 'group'
          ? ConversationType.group
          : ConversationType.single,
      name: json['name'] as String?,
      avatar: json['avatar'] as String?,
      ownerId: json['ownerId'] as String?,
      memberIds: memberIdsJson
          .map((dynamic e) => e as String)
          .toList(growable: false),
      members: membersJson
          .map((dynamic e) => User.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      peer: peerJson == null ? null : User.fromJson(peerJson),
      lastMessage: lastMessageJson == null
          ? null
          : Message.fromJson(lastMessageJson),
      lastSeq: (json['lastSeq'] as num?)?.toInt() ?? 0,
      unread: (json['unread'] as num?)?.toInt() ?? 0,
      lastMsgAt: (json['lastMsgAt'] as num?)?.toInt() ?? 0,
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final ConversationType type;
  final String? name;
  final String? avatar;
  final String? ownerId;
  final List<String> memberIds;
  final List<User> members;
  final User? peer;
  final Message? lastMessage;
  final int lastSeq;
  final int unread;
  final int lastMsgAt;
  final int createdAt;

  /// 列表展示名：群聊用群名，单聊用对方昵称。
  String get displayName {
    if (type == ConversationType.group) {
      return name ?? '群聊';
    }
    return peer?.nickname ?? '会话';
  }

  /// 列表展示头像：群聊用群头像，单聊用对方头像。
  String? get displayAvatar {
    if (type == ConversationType.group) {
      return avatar;
    }
    return peer?.avatar;
  }
}
