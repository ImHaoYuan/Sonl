import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:async/async.dart';

/// 服务端最小烟测脚本（A7）。
/// 用法：先启动服务端并执行 `dart run tool/seed.dart`，再运行：
///   dart tool/smoke.dart
/// 注：服务端运行中同目录再执行 `dart run` 可能因 `.dart_tool/lib/sqlite3.dll`
/// 被占用而失败，直接 `dart tool/smoke.dart` 可绕开原生资产重建。
/// 可用环境变量 `SONL_SMOKE_BASE` 指定地址（默认 http://127.0.0.1:8080）。
Future<void> main() async {
  final base =
      (Platform.environment['SONL_SMOKE_BASE'] ?? 'http://127.0.0.1:8080')
          .trim()
          .replaceFirst(RegExp(r'/+$'), '');
  final http = HttpClient()..findProxy = ((_) => 'DIRECT');
  http.connectionTimeout = const Duration(seconds: 5);
  WebSocket? aliceSocket;
  WebSocket? bobSocket;
  try {
    await _runSmoke(base, http, (a, b) {
      aliceSocket = a;
      bobSocket = b;
    });
    print('SMOKE OK');
  } catch (error, stackTrace) {
    stderr.writeln('SMOKE FAILED: $error');
    stderr.writeln(stackTrace);
    exitCode = 1;
  } finally {
    try {
      await aliceSocket?.close();
    } catch (_) {}
    try {
      await bobSocket?.close();
    } catch (_) {}
    http.close(force: true);
  }
}

Future<void> _runSmoke(
  String base,
  HttpClient http,
  void Function(WebSocket alice, WebSocket bob) onSockets,
) async {
  // 1. 健康检查
  final health = await _request(http, 'GET', '$base/api/health');
  _expect(health.status == 200, 'health 状态码应为 200，实际 ${health.status}');
  _expect((health.data['data'] as Map?)?['status'] == 'ok', 'health 返回非 ok');

  // 2. demo 账号登录
  final aliceLogin = await _login(http, base, 'demo1');
  final bobLogin = await _login(http, base, 'demo2');
  final aliceToken = aliceLogin.token;
  final bobToken = bobLogin.token;
  final aliceId = aliceLogin.userId;
  final bobId = bobLogin.userId;
  _expect(aliceId.isNotEmpty && bobId.isNotEmpty, '登录未返回 userId');

  // 3. 会话列表：确认 seed 已写入单聊与群聊
  final convResult = await _request(
    http,
    'GET',
    '$base/api/conversations',
    token: aliceToken,
  );
  _expect(convResult.status == 200, '会话列表状态码应为 200，实际 ${convResult.status}');
  final conversations =
      (convResult.data['data'] as List).cast<Map<String, dynamic>>();
  String? singleConvId;
  var hasGroup = false;
  for (final conv in conversations) {
    final peer = conv['peer'];
    if (conv['type'] == 'single' && peer is Map && peer['id'] == bobId) {
      singleConvId = conv['id'] as String?;
    }
    if (conv['type'] == 'group') hasGroup = true;
  }
  _expect(
    singleConvId != null && hasGroup,
    '未找到 demo1↔demo2 单聊或群聊，请先执行 dart run tool/seed.dart',
  );

  // 4. 双端 WS 连接与鉴权
  final wsBase = base.replaceFirst(RegExp(r'^http'), 'ws');
  final alice = _WsProbe(await _connectWs(http, '$wsBase/ws'));
  final bob = _WsProbe(await _connectWs(http, '$wsBase/ws'));
  onSockets(alice.socket, bob.socket);
  alice.send('auth', id: 'smoke-auth-a', d: {'token': aliceToken});
  await alice.waitFor('auth.ok');
  bob.send('auth', id: 'smoke-auth-b', d: {'token': bobToken});
  await bob.waitFor('auth.ok');

  // 5. 心跳 ping/pong
  alice.send('ping', id: 'smoke-ping', d: {'ts': 123456});
  final pong =
      await alice.waitFor('pong', where: (f) => f['id'] == 'smoke-ping');
  _expect((pong['d'] as Map?)?['ts'] == 123456, 'pong 未回传 ts');

  // 6. 单聊发送：发送者收 msg.ack，对端收 msg.new
  final clientMsgId =
      'smoke_${DateTime.now().millisecondsSinceEpoch}_${aliceId.hashCode}';
  const content = '[smoke] Sonl 服务端烟测消息';
  alice.send('msg.send', id: 'smoke-send', d: {
    'clientMsgId': clientMsgId,
    'convId': singleConvId,
    'type': 'text',
    'content': content,
  });
  final ack = await alice.waitFor(
    'msg.ack',
    where: (f) => (f['d'] as Map?)?['clientMsgId'] == clientMsgId,
  );
  final ackData = ack['d'] as Map<String, dynamic>;
  _expect(ackData['msgId'] is String, 'msg.ack 缺少 msgId');
  _expect(ackData['seq'] is int, 'msg.ack 缺少 seq');

  final newFrame = await bob.waitFor(
    'msg.new',
    where: (f) =>
        (((f['d'] as Map?)?['message'] as Map?)?['clientMsgId']) == clientMsgId,
  );
  final message = (newFrame['d'] as Map)['message'] as Map;
  _expect(message['content'] == content, 'msg.new 内容不一致');
  _expect(message['convId'] == singleConvId, 'msg.new 会话不一致');
}

({String token, String userId}) _parseLogin(Map<String, dynamic> body) {
  final data = body['data'] as Map<String, dynamic>;
  final user = data['user'] as Map<String, dynamic>;
  return (token: data['token'] as String, userId: user['id'] as String);
}

Future<({String token, String userId})> _login(
  HttpClient http,
  String base,
  String username,
) async {
  final result = await _request(
    http,
    'POST',
    '$base/api/auth/login',
    body: {'username': username, 'password': '123456'},
  );
  _expect(
    result.status == 200,
    '$username 登录失败（HTTP ${result.status}）：${jsonEncode(result.data)}',
  );
  return _parseLogin(result.data);
}

class _HttpResult {
  const _HttpResult(this.status, this.data);
  final int status;
  final Map<String, dynamic> data;
}

Future<_HttpResult> _request(
  HttpClient http,
  String method,
  String url, {
  String? token,
  Map<String, dynamic>? body,
}) async {
  final request = await http.openUrl(method, Uri.parse(url));
  request.headers.set('accept', 'application/json');
  if (token != null) {
    request.headers.set('authorization', 'Bearer $token');
  }
  if (body != null) {
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode(body));
  }
  final response = await request.close();
  final raw = await utf8.decoder.bind(response).join();
  final Map<String, dynamic> decoded;
  try {
    decoded = jsonDecode(raw) as Map<String, dynamic>;
  } catch (_) {
    throw StateError('$method $url 返回非 JSON（HTTP ${response.statusCode}）：$raw');
  }
  return _HttpResult(response.statusCode, decoded);
}

Future<WebSocket> _connectWs(HttpClient http, String url) async {
  final socket = await WebSocket.connect(url, customClient: http)
      .timeout(const Duration(seconds: 5));
  return socket;
}

class _WsProbe {
  _WsProbe(this.socket) : _queue = StreamQueue<dynamic>(socket);

  final WebSocket socket;
  final StreamQueue<dynamic> _queue;

  void send(String t, {String? id, Map<String, dynamic>? d}) {
    socket.add(jsonEncode({
      't': t,
      if (id != null) 'id': id,
      'd': d ?? const <String, dynamic>{},
    }));
  }

  Future<Map<String, dynamic>> waitFor(
    String t, {
    bool Function(Map<String, dynamic> frame)? where,
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (true) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        throw TimeoutException('等待帧 $t 超时');
      }
      final dynamic raw = await _queue.next.timeout(remaining);
      final frame = jsonDecode(raw as String) as Map<String, dynamic>;
      if (frame['t'] != t) continue;
      if (where != null && !where(frame)) continue;
      return frame;
    }
  }
}

void _expect(bool condition, String message) {
  if (!condition) throw StateError(message);
}
