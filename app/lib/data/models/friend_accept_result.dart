import 'conversation.dart';
import 'user.dart';

/// 同意好友申请的结果：新好友 + 复用的单聊会话。
class FriendAcceptResult {
  const FriendAcceptResult({required this.friend, required this.conversation});

  factory FriendAcceptResult.fromJson(Map<String, dynamic> json) {
    return FriendAcceptResult(
      friend: User.fromJson(json['friend'] as Map<String, dynamic>),
      conversation: Conversation.fromJson(
        json['conversation'] as Map<String, dynamic>,
      ),
    );
  }

  final User friend;
  final Conversation conversation;
}
