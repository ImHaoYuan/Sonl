import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 登录成功动画的触发信号：登录页成功登录后调用 [LoginSuccessTrigger.fire]，
/// 首页的庆祝层消费一次待播标记，避免冷启动自动登录重复播放。
final loginSuccessTriggerProvider =
    NotifierProvider<LoginSuccessTrigger, int>(LoginSuccessTrigger.new);

class LoginSuccessTrigger extends Notifier<int> {
  bool _pending = false;

  @override
  int build() => 0;

  void fire() {
    _pending = true;
    state = state + 1;
  }

  bool consumePending() {
    if (!_pending) return false;
    _pending = false;
    return true;
  }

  void discard() {
    _pending = false;
  }
}
