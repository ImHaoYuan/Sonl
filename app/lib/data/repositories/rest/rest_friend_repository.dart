import '../../../core/network/api_client.dart';
import '../../models/friend_accept_result.dart';
import '../../models/friend_request.dart';
import '../../models/user.dart';
import '../friend_repository.dart';

/// 好友仓储的 REST 实现。
class RestFriendRepository implements FriendRepository {
  RestFriendRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<User>> getFriends() async {
    final dynamic data = await _client.get('/api/friends');
    return (data as List<dynamic>)
        .map((dynamic e) => User.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<FriendRequest> sendRequest({
    required String toUserId,
    String? message,
  }) async {
    final dynamic data = await _client.post(
      '/api/friends/requests',
      data: <String, dynamic>{'toUserId': toUserId, 'message': ?message},
    );
    return FriendRequest.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<FriendRequests> getRequests() async {
    final dynamic data = await _client.get('/api/friends/requests');
    return FriendRequests.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<FriendAcceptResult> acceptRequest(String requestId) async {
    final dynamic data = await _client.post(
      '/api/friends/requests/$requestId/accept',
    );
    return FriendAcceptResult.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<void> rejectRequest(String requestId) async {
    await _client.post('/api/friends/requests/$requestId/reject');
  }

  @override
  Future<void> deleteFriend(String userId) async {
    await _client.delete('/api/friends/$userId');
  }
}
