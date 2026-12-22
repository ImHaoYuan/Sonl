import '../../../core/network/api_client.dart';
import '../../models/user.dart';
import '../../models/user_search_item.dart';
import '../user_repository.dart';

/// 用户资料与搜索仓储的 REST 实现。
class RestUserRepository implements UserRepository {
  RestUserRepository(this._client);

  final ApiClient _client;

  @override
  Future<User> getMe() async {
    final dynamic data = await _client.get('/api/me');
    return User.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<User> updateMe({String? nickname, String? avatar, String? bio}) async {
    final Map<String, dynamic> payload = <String, dynamic>{
      'nickname': ?nickname,
      'avatar': ?avatar,
      'bio': ?bio,
    };
    final dynamic data = await _client.patch('/api/me', data: payload);
    return User.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<List<UserSearchItem>> searchUsers(String keyword) async {
    final dynamic data = await _client.get(
      '/api/users/search',
      query: <String, dynamic>{'q': keyword},
    );
    return (data as List<dynamic>)
        .map((dynamic e) => UserSearchItem.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }
}
