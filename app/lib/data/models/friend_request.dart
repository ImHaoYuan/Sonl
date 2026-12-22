import 'user.dart';

/// 好友申请状态，与协议 `status` 一致。
enum FriendRequestStatus { pending, accepted, rejected }

/// 好友申请实体，对应协议 `FriendRequest`。
class FriendRequest {
  const FriendRequest({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.status,
    required this.createdAt,
    this.message,
    this.fromUser,
    this.toUser,
  });

  factory FriendRequest.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? fromUserJson =
        json['fromUser'] as Map<String, dynamic>?;
    final Map<String, dynamic>? toUserJson =
        json['toUser'] as Map<String, dynamic>?;

    return FriendRequest(
      id: json['id'] as String,
      fromId: json['fromId'] as String,
      toId: json['toId'] as String,
      status: _parseStatus(json['status'] as String?),
      message: json['message'] as String?,
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
      fromUser: fromUserJson == null ? null : User.fromJson(fromUserJson),
      toUser: toUserJson == null ? null : User.fromJson(toUserJson),
    );
  }

  final String id;
  final String fromId;
  final String toId;
  final FriendRequestStatus status;
  final String? message;
  final int createdAt;
  final User? fromUser;
  final User? toUser;

  static FriendRequestStatus _parseStatus(String? value) {
    switch (value) {
      case 'accepted':
        return FriendRequestStatus.accepted;
      case 'rejected':
        return FriendRequestStatus.rejected;
      default:
        return FriendRequestStatus.pending;
    }
  }
}

/// 好友申请列表：收到与发出两份。
class FriendRequests {
  const FriendRequests({required this.incoming, required this.outgoing});

  factory FriendRequests.fromJson(Map<String, dynamic> json) {
    final List<dynamic> incomingJson =
        json['incoming'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> outgoingJson =
        json['outgoing'] as List<dynamic>? ?? const <dynamic>[];

    return FriendRequests(
      incoming: incomingJson
          .map((dynamic e) => FriendRequest.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      outgoing: outgoingJson
          .map((dynamic e) => FriendRequest.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final List<FriendRequest> incoming;
  final List<FriendRequest> outgoing;
}
