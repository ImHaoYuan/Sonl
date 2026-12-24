import 'dart:async';
import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'package:sonl_server/app.dart';
import 'package:sonl_server/config.dart';
import 'package:sonl_server/db/schema.dart';
import 'package:sonl_server/middleware/error_middleware.dart';
import 'package:sonl_server/middleware/logging_middleware.dart';

void main() {
  group('A7 请求日志中间件', () {
    test('成功请求记录方法、路径、状态码与耗时', () async {
      final lines = <String>[];
      final handler = requestLoggingMiddleware(
        writer: lines.add,
      ).addHandler((request) => Response.ok('ok'));

      final response = await handler(
        Request('GET', Uri.parse('http://localhost:8080/api/health?a=1')),
      );

      expect(response.statusCode, 200);
      expect(lines, hasLength(1));
      expect(
        lines.single,
        matches(
          RegExp(r'^\[.+\] GET /api/health 200 \d+ms$'),
        ),
      );
      expect(lines.single, isNot(contains('a=1')));
    });

    test('日志在错误中间件外层时能记录异常转换后的 500 状态', () async {
      final lines = <String>[];
      final handler = requestLoggingMiddleware(
        writer: lines.add,
      ).addMiddleware(errorMiddleware()).addHandler((request) {
        throw StateError('boom');
      });

      final response = await handler(
        Request('POST', Uri.parse('http://localhost:8080/api/boom')),
      );

      expect(response.statusCode, 500);
      final body =
          jsonDecode(await response.readAsString()) as Map<String, dynamic>;
      expect(body['code'], 'INTERNAL');
      expect(lines, hasLength(1));
      expect(
        lines.single,
        matches(RegExp(r'^\[.+\] POST /api/boom 500 \d+ms$')),
      );
    });

    test('SonlApp 已挂载请求日志：health 与 404 均输出日志', () async {
      final lines = <String>[];
      final db = sqlite3.openInMemory();
      addTearDown(db.close);
      initSchema(db);
      final app = SonlApp(config: const ServerConfig(), db: db);
      addTearDown(app.dispose);

      await runZoned(
        () async {
          await app.handler(
            Request('GET', Uri.parse('http://localhost:8080/api/health')),
          );
          await app.handler(
            Request('GET', Uri.parse('http://localhost:8080/api/nope')),
          );
        },
        zoneSpecification: ZoneSpecification(
          print: (_, __, ___, line) => lines.add(line),
        ),
      );

      expect(
        lines.any((line) => line.contains('GET /api/health 200')),
        isTrue,
        reason: '日志内容：$lines',
      );
      expect(
        lines.any((line) => line.contains('GET /api/nope 404')),
        isTrue,
        reason: '日志内容：$lines',
      );
    });
  });
}
