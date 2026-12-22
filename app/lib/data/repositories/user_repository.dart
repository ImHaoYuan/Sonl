import '../models/user.dart';
import '../models/user_search_item.dart';

/// 用户资料与搜索仓储（协议 §3.1、§3.4）。
abstract class UserRepository {
  Future<User> getMe();

  Future<User> updateMe({String? nickname, String? avatar, String? bio});

  Future<List<UserSearchItem>> searchUsers(String keyword);
}
