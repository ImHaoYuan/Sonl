import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/error_mapper.dart';
import '../../data/models/auth_session.dart';
import '../../data/models/user.dart';
import '../../data/repositories/repository_providers.dart';

/// 登录态：持有当前会话，负责自动登录、登录/注册与退出。
class AuthController extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    final String? token = await ref.read(tokenStoreProvider).readToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    try {
      final User user = await ref.read(userRepositoryProvider).getMe();
      return AuthSession(token: token, user: user);
    } on AppException catch (error) {
      // Token 失效由 ApiClient 清除，这里只需回到未登录态。
      if (error.code == AppErrorCode.authInvalid) {
        return null;
      }
      rethrow;
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    await _authenticate(
      () => ref
          .read(authRepositoryProvider)
          .login(username: username, password: password),
    );
  }

  Future<void> register({
    required String username,
    required String password,
    required String nickname,
  }) async {
    await _authenticate(
      () => ref
          .read(authRepositoryProvider)
          .register(username: username, password: password, nickname: nickname),
    );
  }

  Future<void> logout() async {
    await ref.read(tokenStoreProvider).clearToken();
    state = const AsyncData<AuthSession?>(null);
  }

  /// 401 失效：Token 已由 ApiClient 清除，这里只清登录态并交给路由守卫。
  void expireSession() {
    if (state.value != null) {
      state = const AsyncData<AuthSession?>(null);
    }
  }

  /// 更新昵称/签名：成功后替换会话里的用户，失败保持原状态并抛出。
  Future<void> updateProfile({String? nickname, String? bio}) async {
    final AuthSession? current = state.value;
    if (current == null) {
      return;
    }
    final User updated = await ref
        .read(userRepositoryProvider)
        .updateMe(nickname: nickname, bio: bio);
    state = AsyncData<AuthSession?>(
      AuthSession(token: current.token, user: updated),
    );
  }

  Future<void> _authenticate(Future<AuthSession> Function() request) async {
    state = const AsyncLoading<AuthSession?>();
    try {
      final AuthSession session = await request();
      await ref.read(tokenStoreProvider).saveToken(session.token);
      state = AsyncData<AuthSession?>(session);
    } catch (error, stackTrace) {
      state = AsyncError<AuthSession?>(error, stackTrace);
      rethrow;
    }
  }
}

final AsyncNotifierProvider<AuthController, AuthSession?>
authControllerProvider = AsyncNotifierProvider<AuthController, AuthSession?>(
  AuthController.new,
);
