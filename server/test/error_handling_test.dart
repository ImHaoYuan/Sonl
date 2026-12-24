import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'package:sonl_server/app.dart';
import 'package:sonl_server/config.dart';
import 'package:sonl_server/db/schema.dart';
import 'package:sonl_server/middleware/error_middleware.dart';
import 'package:sonl_server/services/auth_service.dart';
import 'package:sonl_server/ws/connection_registry.dart';
import 'package:sonl_server/ws/frames.dart';
import 'package:sonl_server/ws/handlers/message_handler.dart';
import 'package:sonl_server/ws/ws_gateway.dart';

import 'support/ws_test_client.dart';

/// 模拟 `msg.send` 处理器内部抛出未预期异常。
class _ThrowingMessageHandler extends MessageHandler {
  _ThrowingMessageHandler(SonlApp app)
      : super(messageService: app.messageService, registry: app.registry);

  @override
  void handleSend(WsConnection connection, WsFrame frame) {
    throw StateError('simulated handler failure');
  }
}

void main() {
  const config = ServerConfig(
    dbPath: ':memory:',
    jwtSecret: 'test-secret',
    jwtTtl: Duration(days: 7),
  );

  group('A7 错误兜底与 WS 加固', () {
    test('REST 非法 JSON 请求体返回 400 VALIDATION_ERROR 统一信封', () async {
      final db = sqlite3.openInMemory();
      addTearDown(db.close);
      initSchema(db);
      final app = SonlApp(config: config, db: db);
      addTearDown(app.dispose);

      final response = await app.handler(Request(
        'POST',
        Uri.parse('http://localhost:8080/api/auth/login'),
        headers: {'content-type': 'application/json'},
        body: '{not-json',
      ));

      expect(response.statusCode, 400);
      expect(response.headers['content-type'], contains('application/json'));
      final body =
          jsonDecode(await response.readAsString()) as Map<String, dynamic>;
      expect(body['code'], 'VALIDATION_ERROR');
      expect(body['message'], isA<String>());
    });

    test('未预期异常由全局中间件转为 500 INTERNAL 统一信封', () async {
      final handler = errorMiddleware().addHandler((request) {
        throw StateError('unexpected boom');
      });

      final response = await handler(
        Request('GET', Uri.parse('http://localhost:8080/api/boom')),
      );

      expect(response.statusCode, 500);
      final body =
          jsonDecode(await response.readAsString()) as Map<String, dynamic>;
      expect(body['code'], 'INTERNAL');
      expect(body.containsKey('data'), isFalse);
    });

    test('WS 帧处理器抛出异常时回 err(INTERNAL) 且连接仍可继续使用', () async {
      final db = sqlite3.openInMemory();
      addTearDown(db.close);
      initSchema(db);
      final app = SonlApp(config: config, db: db);
      addTearDown(app.dispose);

      final registerResponse = await app.handler(Request(
        'POST',
        Uri.parse('http://localhost:8080/api/auth/register'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({
          'username': 'wsboom',
          'password': '123456',
          'nickname': '异常测试',
        }),
      ));
      expect(registerResponse.statusCode, 200);
      final registerBody = jsonDecode(await registerResponse.readAsString())
          as Map<String, dynamic>;
      final token =
          (registerBody['data'] as Map<String, dynamic>)['token'] as String;

      final gateway = WsGateway(
        db: db,
        authService: AuthService(db: db, config: config),
        registry: app.registry,
        messageHandler: _ThrowingMessageHandler(app),
      );
      addTearDown(gateway.dispose);
      final server = await shelf_io.serve(gateway.handler, '127.0.0.1', 0);
      addTearDown(() => server.close(force: true));

      final client = await WsTestClient.connect(server.port);
      addTearDown(client.close);
      client.send('auth', id: 'auth-1', d: {'token': token});
      await client.expectFrame('auth.ok');

      client.send('msg.send', id: 'send-1', d: {
        'clientMsgId': 'c-1',
        'convId': 'conv_missing',
        'type': 'text',
        'content': 'hello',
      });
      final errorFrame = await client.expectFrame('err');
      final errorData = errorFrame['d'] as Map<String, dynamic>;
      expect(errorData['code'], 'INTERNAL');
      expect(errorData['refId'], 'send-1');

      // 异常之后同一连接仍能正常处理后续帧。
      client.send('ping', id: 'ping-1', d: {'ts': 12345});
      final pong = await client.expectFrame('pong');
      expect(pong['id'], 'ping-1');
      expect(pong['d']['ts'], 12345);
    });
  });
}
