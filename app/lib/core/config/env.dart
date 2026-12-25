/// 运行期环境配置：地址与超时集中在此，页面不直接读 `--dart-define`。
class Env {
  const Env._();

  /// REST 基址。默认值对应 Android 模拟器访问宿主机；
  /// 真机用 `--dart-define=API_BASE=http://<电脑局域网IP>:8080` 覆盖。
  static const String apiBase = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'http://10.0.2.2:8080',
  );

  /// WS 基址由 REST 基址派生（http→ws、https→wss），不单独配置。
  static String get wsBase =>
      '${apiBase.replaceFirst(RegExp('^http'), 'ws')}/ws';

  /// 把协议里的相对资源路径（如 `/files/xxx.png`）解析为绝对地址；
  /// 已是 http(s) 绝对地址时原样返回。
  static String resolveUrl(String path) {
    final value = path.trim();
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    final base = Uri.tryParse(apiBase);
    if (base == null) return value;
    final origin = Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
    );
    return origin.resolve(value).toString();
  }

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
