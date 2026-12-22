import 'user.dart';

/// 用户搜索结果：用户信息 + 是否已是好友。
class UserSearchItem {
  const UserSearchItem({required this.user, required this.isFriend});

  factory UserSearchItem.fromJson(Map<String, dynamic> json) {
    return UserSearchItem(
      user: User.fromJson(json),
      isFriend: json['isFriend'] as bool? ?? false,
    );
  }

  final User user;
  final bool isFriend;
}
