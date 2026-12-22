import '../models/auth_session.dart';

/// 账号仓储：注册、登录（协议 §3.3）。
abstract class AuthRepository {
  Future<AuthSession> login({
    required String username,
    required String password,
  });

  Future<AuthSession> register({
    required String username,
    required String password,
    required String nickname,
  });
}
