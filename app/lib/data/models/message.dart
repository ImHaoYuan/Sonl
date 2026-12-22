/// 消息类型，与协议 `type` 一致。
enum MessageType { text, image, system }

/// 消息实体，对应协议 `Message`；排序与游标只认 [seq]。
class Message {
  const Message({
    required this.id,
    required this.convId,
    required this.senderId,
    required this.seq,
    required this.type,
    required this.content,
    required this.createdAt,
    this.clientMsgId,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      convId: json['convId'] as String,
      senderId: json['senderId'] as String,
      seq: (json['seq'] as num?)?.toInt() ?? 0,
      type: _parseType(json['type'] as String?),
      content: json['content'] as String? ?? '',
      clientMsgId: json['clientMsgId'] as String?,
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String convId;
  final String senderId;
  final int seq;
  final MessageType type;
  final String content;
  final String? clientMsgId;
  final int createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'convId': convId,
      'senderId': senderId,
      'seq': seq,
      'type': type.name,
      'content': content,
      'clientMsgId': clientMsgId,
      'createdAt': createdAt,
    };
  }

  static MessageType _parseType(String? value) {
    switch (value) {
      case 'image':
        return MessageType.image;
      case 'system':
        return MessageType.system;
      default:
        return MessageType.text;
    }
  }
}
