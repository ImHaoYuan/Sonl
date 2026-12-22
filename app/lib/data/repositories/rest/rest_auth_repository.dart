import '../../../core/network/api_client.dart';
import '../../models/auth_session.dart';
import '../auth_repository.dart';

/// 账号仓储的 REST 实现。
class RestAuthRepository implements AuthRepository {
  RestAuthRepository(this._client);

  final ApiClient _client;

  @override
  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final dynamic data = await _client.post(
      '/api/auth/login',
      data: <String, dynamic>{'username': username, 'password': password},
      auth: false,
    );
    return AuthSession.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<AuthSession> register({
    required String username,
    required String password,
    required String nickname,
  }) async {
    final dynamic data = await _client.post(
      '/api/auth/register',
      data: <String, dynamic>{
        'username': username,
        'password': password,
        'nickname': nickname,
      },
      auth: false,
    );
    return AuthSession.fromJson(data as Map<String, dynamic>);
  }
}
