import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/friend_request.dart';
import '../../data/models/user.dart';
import '../../data/repositories/repository_providers.dart';

/// 好友列表（含在线状态）。
final FutureProvider<List<User>> friendsProvider = FutureProvider<List<User>>(
  (Ref ref) => ref.watch(friendRepositoryProvider).getFriends(),
);

/// 收到/发出的好友申请。
final FutureProvider<FriendRequests> friendRequestsProvider =
    FutureProvider<FriendRequests>(
      (Ref ref) => ref.watch(friendRepositoryProvider).getRequests(),
    );
