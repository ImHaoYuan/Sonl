import 'dart:async';

/// 会话级事件广播：401 失效时通知登录态与路由守卫（B4/B5 接入）。
class SessionEvents {
  final StreamController<void> _unauthorized =
      StreamController<void>.broadcast();

  Stream<void> get onUnauthorized => _unauthorized.stream;

  void notifyUnauthorized() {
    if (!_unauthorized.isClosed) {
      _unauthorized.add(null);
    }
  }

  void dispose() {
    _unauthorized.close();
  }
}
