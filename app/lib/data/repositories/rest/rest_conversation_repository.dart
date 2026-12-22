import '../../../core/network/api_client.dart';
import '../../models/conversation.dart';
import '../../models/message.dart';
import '../conversation_repository.dart';

/// 会话与消息仓储的 REST 实现。
class RestConversationRepository implements ConversationRepository {
  RestConversationRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Conversation>> getConversations() async {
    final dynamic data = await _client.get('/api/conversations');
    return _parseList(data);
  }

  @override
  Future<List<Conversation>> getGroups() async {
    final dynamic data = await _client.get('/api/groups');
    return _parseList(data);
  }

  @override
  Future<Conversation> create({
    required ConversationType type,
    required List<String> memberIds,
    String? name,
  }) async {
    final dynamic data = await _client.post(
      '/api/conversations',
      data: <String, dynamic>{
        'type': type.name,
        'memberIds': memberIds,
        'name': ?name,
      },
    );
    return Conversation.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<List<Message>> getMessages(
    String conversationId, {
    int? beforeSeq,
    int? afterSeq,
    int limit = 30,
  }) async {
    final Map<String, dynamic> query = <String, dynamic>{'limit': limit};
    if (beforeSeq != null) {
      query['beforeSeq'] = beforeSeq;
    }
    if (afterSeq != null) {
      query['afterSeq'] = afterSeq;
    }

    final dynamic data = await _client.get(
      '/api/conversations/$conversationId/messages',
      query: query,
    );
    return (data as List<dynamic>)
        .map((dynamic e) => Message.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<Conversation> addMembers(
    String conversationId,
    List<String> userIds,
  ) async {
    final dynamic data = await _client.post(
      '/api/conversations/$conversationId/members',
      data: <String, dynamic>{'userIds': userIds},
    );
    return Conversation.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> removeMember(String conversationId, String userId) async {
    await _client.delete('/api/conversations/$conversationId/members/$userId');
  }

  @override
  Future<void> markRead(String conversationId, int seq) async {
    await _client.post(
      '/api/conversations/$conversationId/read',
      data: <String, dynamic>{'seq': seq},
    );
  }

  List<Conversation> _parseList(dynamic data) {
    return (data as List<dynamic>)
        .map((dynamic e) => Conversation.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }
}
