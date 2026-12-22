/// 用户实体，对应协议 `User`。
class User {
  const User({
    required this.id,
    required this.username,
    required this.nickname,
    required this.createdAt,
    this.avatar,
    this.bio,
    this.online = false,
    this.lastSeenAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      username: json['username'] as String,
      nickname: json['nickname'] as String,
      avatar: json['avatar'] as String?,
      bio: json['bio'] as String?,
      online: json['online'] as bool? ?? false,
      lastSeenAt: (json['lastSeenAt'] as num?)?.toInt(),
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String username;
  final String nickname;
  final String? avatar;
  final String? bio;
  final bool online;
  final int? lastSeenAt;
  final int createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'username': username,
      'nickname': nickname,
      'avatar': avatar,
      'bio': bio,
      'online': online,
      'lastSeenAt': lastSeenAt,
      'createdAt': createdAt,
    };
  }
}
