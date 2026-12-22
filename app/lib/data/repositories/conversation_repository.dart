import '../models/conversation.dart';
import '../models/message.dart';

/// 会话与消息仓储：列表、建会话、历史分页、成员与已读（协议 §3.5）。
abstract class ConversationRepository {
  Future<List<Conversation>> getConversations();

  Future<List<Conversation>> getGroups();

  Future<Conversation> create({
    required ConversationType type,
    required List<String> memberIds,
    String? name,
  });

  Future<List<Message>> getMessages(
    String conversationId, {
    int? beforeSeq,
    int? afterSeq,
    int limit = 30,
  });

  Future<Conversation> addMembers(String conversationId, List<String> userIds);

  Future<void> removeMember(String conversationId, String userId);

  Future<void> markRead(String conversationId, int seq);
}
