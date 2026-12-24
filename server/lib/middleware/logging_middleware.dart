import 'package:shelf/shelf.dart';

/// 日志输出函数，默认写到标准输出；测试可注入捕获实现。
typedef LogWriter = void Function(String line);

/// 统一 HTTP 请求日志（A7）：记录请求开始时间、方法、路径、状态码与耗时（毫秒）。
///
/// 应放在全局中间件最外层，这样 [errorMiddleware] 转换出的 500 响应也能记录最终状态码；
/// WebSocket 升级抛出的 [HijackException] 属于正常控制流，记录为 101 后继续向上抛。
Middleware requestLoggingMiddleware({LogWriter? writer}) {
  final write = writer ?? print;
  return (Handler innerHandler) {
    return (Request request) async {
      final startedAt = DateTime.now();
      final stopwatch = Stopwatch()..start();
      final method = request.method;
      final path = request.requestedUri.path;
      final prefix = '[${startedAt.toIso8601String()}] $method $path';

      try {
        final response = await innerHandler(request);
        stopwatch.stop();
        write(
            '$prefix ${response.statusCode} ${stopwatch.elapsedMilliseconds}ms');
        return response;
      } on HijackException {
        stopwatch.stop();
        write('$prefix 101 ${stopwatch.elapsedMilliseconds}ms');
        rethrow;
      } catch (_) {
        stopwatch.stop();
        write('$prefix 500 ${stopwatch.elapsedMilliseconds}ms');
        rethrow;
      }
    };
  };
}
