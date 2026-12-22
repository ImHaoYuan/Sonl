import '../models/friend_accept_result.dart';
import '../models/friend_request.dart';
import '../models/user.dart';

/// 好友仓储：列表、申请、同意/拒绝、删除（协议 §3.4）。
abstract class FriendRepository {
  Future<List<User>> getFriends();

  Future<FriendRequest> sendRequest({
    required String toUserId,
    String? message,
  });

  Future<FriendRequests> getRequests();

  Future<FriendAcceptResult> acceptRequest(String requestId);

  Future<void> rejectRequest(String requestId);

  Future<void> deleteFriend(String userId);
}
