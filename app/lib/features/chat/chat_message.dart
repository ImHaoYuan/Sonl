import '../../data/models/message.dart';

/// 本地消息的显示与发送状态。
///
/// - `queued`：当前离线，消息已入本地队列等待连接恢复后按序发送。
enum MessageStatus { sending, sent, failed, queued }

/// id 在重试和确认后保持不变，服务端字段单独保存。
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.isMine,
    this.type = 'text',
    this.status = MessageStatus.sent,
    this.clientMsgId,
    this.serverId,
    this.seq,
    this.senderId,
    this.senderNickname,
    this.senderAvatar,
  });

  final String id;
  final String type;
  final String content;
  final DateTime createdAt;
  final bool isMine;
  final MessageStatus status;
  final String? clientMsgId;
  final String? serverId;
  final int? seq;
  final String? senderId;
  final String? senderNickname;
  final String? senderAvatar;

  bool get isImage => type == 'image';
  bool get isText => type == 'text';

  /// 会话列表/通知等纯文本场景的预览文案。
  String get preview => isImage ? '[图片]' : content;

  /// 将服务端协议 Message（REST 历史或 WS `msg.new`）转为界面消息。
  factory ChatMessage.fromProtocol(
    Message message, {
    required String currentUserId,
    String? senderNickname,
    String? senderAvatar,
  }) {
    return ChatMessage(
      id: message.id,
      type: message.type,
      content: message.content,
      createdAt: DateTime.fromMillisecondsSinceEpoch(message.createdAt),
      isMine: message.senderId == currentUserId,
      status: MessageStatus.sent,
      clientMsgId: message.clientMsgId,
      serverId: message.id,
      seq: message.seq,
      senderId: message.senderId,
      senderNickname: senderNickname,
      senderAvatar: senderAvatar,
    );
  }

  ChatMessage copyWith({
    DateTime? createdAt,
    String? type,
    MessageStatus? status,
    String? serverId,
    int? seq,
  }) {
    return ChatMessage(
      id: id,
      type: type ?? this.type,
      content: content,
      createdAt: createdAt ?? this.createdAt,
      isMine: isMine,
      status: status ?? this.status,
      clientMsgId: clientMsgId,
      serverId: serverId ?? this.serverId,
      seq: seq ?? this.seq,
      senderId: senderId,
      senderNickname: senderNickname,
      senderAvatar: senderAvatar,
    );
  }
}
