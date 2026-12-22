/// 账号表单校验：与 `docs/protocol.md` §1.5 的字段规则一致。
abstract final class AuthValidators {
  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9_]{3,20}$');

  static String? username(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '请输入用户名';
    }
    if (!_usernamePattern.hasMatch(text)) {
      return '用户名需 3–20 位字母、数字或下划线';
    }
    return null;
  }

  static String? password(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) {
      return '请输入密码';
    }
    if (text.length < 6) {
      return '密码至少 6 位';
    }
    if (text.length > 64) {
      return '密码最多 64 位';
    }
    return null;
  }

  static String? nickname(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '请输入昵称';
    }
    if (text.length > 20) {
      return '昵称最多 20 个字符';
    }
    return null;
  }
}
