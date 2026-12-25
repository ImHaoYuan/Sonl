import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'package:sonl_server/app.dart';
import 'package:sonl_server/config.dart';
import 'package:sonl_server/db/schema.dart';
import 'package:sonl_server/ws/ws_gateway.dart';

import 'support/ws_test_client.dart';

void main() {
  const config = ServerConfig(
    dbPath: ':memory:',
    jwtSecret: 'test-secret',
    jwtTtl: Duration(days: 7),
  );

  /// 缩短自动补发延迟，加速 3 秒计时相关用例（默认值仍为 3 秒）。
  const typingTimeout = Duration(milliseconds: 350);

  late Database db;
  late SonlApp app;
  late HttpServer server;
  late int port;
  final clients = <WsTestClient>[];

  setUp(() async {
    db = sqlite3.openInMemory();
    initSchema(db);
    app = SonlApp(
      config: config,
      db: db,
      wsOptions: const WsGatewayOptions(typingTimeout: typingTimeout),
    );
    server = await shelf_io.serve(app.handler, '127.0.0.1', 0);
    port = server.port;
  });

  tearDown(() async {
    for (final client in clients) {
      await client.close();
    }
    clients.clear();
    await app.dispose();
    await server.close(force: true);
    db.close();
  });

  Future<({String token, String userId})> register(String username) async {
    final response = await app.handler(
      Request(
        'POST',
        Uri.parse('http://localhost:8080/api/auth/register'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': '123456',
          'nickname': '用户$username',
        }),
      ),
    );
    final body =
        jsonDecode(await response.readAsString()) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return (
      token: data['token'] as String,
      userId: (data['user'] as Map<String, dynamic>)['id'] as String,
    );
  }

  void addFriendship(String a, String b) {
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final pair in [
      [a, b],
      [b, a],
    ]) {
      db.execute(
        'INSERT OR IGNORE INTO friendships (user_id, friend_id, created_at) '
        'VALUES (?, ?, ?)',
        [pair[0], pair[1], now],
      );
    }
  }

  String ensureSingle(String a, String b) {
    addFriendship(a, b);
    return app.conversationService.ensureSingleConversation(
      creatorId: a,
      peerId: b,
    );
  }

  String ensureGroup(String ownerId, List<String> memberIds) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final convId = 'conv_group_$now';
    db.execute(
      'INSERT INTO conversations (id, type, name, owner_id, created_at) '
      'VALUES (?, ?, ?, ?, ?)',
      [convId, 'group', '测试群', ownerId, now],
    );
    for (final member in [ownerId, ...memberIds]) {
      db.execute(
        'INSERT OR IGNORE INTO conversation_members '
        '(conv_id, user_id, role, joined_at) VALUES (?, ?, ?, ?)',
        [convId, member, member == ownerId ? 'owner' : 'member', now],
      );
    }
    return convId;
  }

  Future<WsTestClient> connectAuthed(String token) async {
    final client = await WsTestClient.connect(port);
    clients.add(client);
    client.send('auth', id: 'auth-1', d: {'token': token});
    await client.expectFrame('auth.ok');
    return client;
  }

  /// 跳过 presence 等非目标帧，直到收到指定类型帧。
  Future<Map<String, dynamic>> expectType(
    WsTestClient client,
    String type, {
    Duration timeout = const Duration(seconds: 2),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (true) {
      final remaining = deadline.difference(DateTime.now());
      final frame = await client.nextFrame(
        timeout: remaining.isNegative ? Duration.zero : remaining,
      );
      if (frame['t'] == type) return frame;
    }
  }

  /// 用 ping/pong 作为屏障，返回 pong 之前收到的全部帧类型。
  Future<List<String>> barrierTypes(
    WsTestClient client, {
    required int ts,
  }) async {
    final types = <String>[];
    client.send('ping', id: 'bar-$ts', d: {'ts': ts});
    while (true) {
      final frame = await client.nextFrame();
      final t = frame['t'] as String;
      if (t == 'pong' && frame['d']['ts'] == ts) return types;
      types.add(t);
    }
  }

  group('A Step58 typing 帧', () {
    test('成员校验：向其他在线成员广播，非成员报错，参数不合法报错', () async {
      final alice = await register('alice');
      final bob = await register('bob');
      final carol = await register('carol');
      final convId = ensureSingle(alice.userId, bob.userId);
      final aliceClient = await connectAuthed(alice.token);
      final bobClient = await connectAuthed(bob.token);
      final carolClient = await connectAuthed(carol.token);

      aliceClient.send(
        'typing',
        id: 't1',
        d: {'convId': convId, 'typing': true},
      );
      final frame = await expectType(bobClient, 'typing');
      expect(frame['d'], {
        'convId': convId,
        'userId': alice.userId,
        'typing': true,
      });

      // 发送者本人不收到自己的 typing；非成员也不收到。
      expect(await barrierTypes(aliceClient, ts: 101), isNot(contains('typing')));
      expect(await barrierTypes(carolClient, ts: 102), isNot(contains('typing')));

      // 非成员发送 → FORBIDDEN，refId 回传。
      carolClient.send(
        'typing',
        id: 't2',
        d: {'convId': convId, 'typing': true},
      );
      var err = await expectType(carolClient, 'err');
      expect(err['d']['code'], 'FORBIDDEN');
      expect(err['d']['refId'], 't2');
      expect(await barrierTypes(bobClient, ts: 103), isNot(contains('typing')));

      // 参数不合法 → VALIDATION_ERROR。
      aliceClient.send('typing', id: 't3', d: {'convId': convId, 'typing': '1'});
      err = await expectType(aliceClient, 'err');
      expect(err['d']['code'], 'VALIDATION_ERROR');
      expect(err['d']['refId'], 't3');

      aliceClient.send('typing', id: 't4', d: {'typing': true});
      err = await expectType(aliceClient, 'err');
      expect(err['d']['code'], 'VALIDATION_ERROR');
      expect(err['d']['refId'], 't4');

      // 会话不存在 → NOT_FOUND。
      aliceClient.send(
        'typing',
        id: 't5',
        d: {'convId': 'conv_missing', 'typing': true},
      );
      err = await expectType(aliceClient, 'err');
      expect(err['d']['code'], 'NOT_FOUND');
      expect(err['d']['refId'], 't5');

      // 连接仍可用。
      expect(await barrierTypes(aliceClient, ts: 104), isEmpty);
    });

    test('群聊向会话内其他在线成员广播，离线成员与局外人不受影响', () async {
      final alice = await register('alice');
      final bob = await register('bob');
      final carol = await register('carol');
      final dave = await register('dave');
      final convId = ensureGroup(alice.userId, [bob.userId, carol.userId]);
      final aliceClient = await connectAuthed(alice.token);
      final bobClient = await connectAuthed(bob.token);
      final daveClient = await connectAuthed(dave.token);
      // carol 离线，不应影响广播。

      bobClient.send('typing', id: 'g1', d: {'convId': convId, 'typing': true});
      final frame = await expectType(aliceClient, 'typing');
      expect(frame['d'], {
        'convId': convId,
        'userId': bob.userId,
        'typing': true,
      });
      expect(
        await barrierTypes(aliceClient, ts: 201),
        isNot(contains('typing')),
      );
      expect(
        await barrierTypes(daveClient, ts: 202),
        isNot(contains('typing')),
      );
    });

    test('最后一次 typing=true 后自动补发 typing=false', () async {
      final alice = await register('alice');
      final bob = await register('bob');
      final convId = ensureSingle(alice.userId, bob.userId);
      final aliceClient = await connectAuthed(alice.token);
      final bobClient = await connectAuthed(bob.token);

      final stopwatch = Stopwatch()..start();
      aliceClient.send(
        'typing',
        id: 'auto-1',
        d: {'convId': convId, 'typing': true},
      );
      final started = await expectType(bobClient, 'typing');
      expect(started['d']['typing'], true);

      final stopped = await expectType(bobClient, 'typing');
      stopwatch.stop();
      expect(stopped['d'], {
        'convId': convId,
        'userId': alice.userId,
        'typing': false,
      });
      // 自动补发发生在约一个 typingTimeout 之后（留足调度余量）。
      expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(250));

      // 自动补发只发一次。
      final types = await barrierTypes(bobClient, ts: 301);
      expect(types, isNot(contains('typing')));
      expect(
        await barrierTypes(aliceClient, ts: 302),
        isNot(contains('typing')),
      );
    });

    test('重复 typing=true 重置计时，只补发一次 false', () async {
      final alice = await register('alice');
      final bob = await register('bob');
      final convId = ensureSingle(alice.userId, bob.userId);
      final aliceClient = await connectAuthed(alice.token);
      final bobClient = await connectAuthed(bob.token);

      aliceClient.send(
        'typing',
        id: 'r1',
        d: {'convId': convId, 'typing': true},
      );
      expect((await expectType(bobClient, 'typing'))['d']['typing'], true);

      await Future<void>.delayed(const Duration(milliseconds: 200));
      aliceClient.send(
        'typing',
        id: 'r2',
        d: {'convId': convId, 'typing': true},
      );
      expect((await expectType(bobClient, 'typing'))['d']['typing'], true);

      // 距第一次 true 已超过一个 typingTimeout + 余量，但计时已重置：
      // 此时还没有自动 false。
      await Future<void>.delayed(const Duration(milliseconds: 240));
      expect(await barrierTypes(bobClient, ts: 401), isNot(contains('typing')));

      // 第二次 true 后约一个 typingTimeout 收到一次 false。
      final stopped = await expectType(bobClient, 'typing');
      expect(stopped['d']['typing'], false);

      final extra = await barrierTypes(bobClient, ts: 402);
      expect(extra, isNot(contains('typing')));
    });

    test('显式 typing=false 立即广播并取消自动补发', () async {
      final alice = await register('alice');
      final bob = await register('bob');
      final convId = ensureSingle(alice.userId, bob.userId);
      final aliceClient = await connectAuthed(alice.token);
      final bobClient = await connectAuthed(bob.token);

      aliceClient.send(
        'typing',
        id: 'f1',
        d: {'convId': convId, 'typing': true},
      );
      expect((await expectType(bobClient, 'typing'))['d']['typing'], true);

      aliceClient.send(
        'typing',
        id: 'f2',
        d: {'convId': convId, 'typing': false},
      );
      final stopped = await expectType(bobClient, 'typing');
      expect(stopped['d']['typing'], false);

      // 等待超过 typingTimeout 后不应再次收到补发 false。
      await Future<void>.delayed(typingTimeout + const Duration(milliseconds: 120));
      expect(await barrierTypes(bobClient, ts: 501), isNot(contains('typing')));
    });

    test('连接断开后清理计时器，不再补发 typing=false', () async {
      final alice = await register('alice');
      final bob = await register('bob');
      final convId = ensureSingle(alice.userId, bob.userId);
      final aliceClient = await connectAuthed(alice.token);
      final bobClient = await connectAuthed(bob.token);

      aliceClient.send(
        'typing',
        id: 'd1',
        d: {'convId': convId, 'typing': true},
      );
      expect((await expectType(bobClient, 'typing'))['d']['typing'], true);

      await aliceClient.close();
      await Future<void>.delayed(typingTimeout + const Duration(milliseconds: 150));
      expect(await barrierTypes(bobClient, ts: 601), isNot(contains('typing')));
    });

    test('连接被新登录替换后清理旧连接计时器，新连接 typing 正常', () async {
      final alice = await register('alice');
      final bob = await register('bob');
      final convId = ensureSingle(alice.userId, bob.userId);
      final aliceOld = await connectAuthed(alice.token);
      final bobClient = await connectAuthed(bob.token);

      aliceOld.send(
        'typing',
        id: 'rep-1',
        d: {'convId': convId, 'typing': true},
      );
      expect((await expectType(bobClient, 'typing'))['d']['typing'], true);

      // 新连接顶替旧连接。
      final aliceNew = await connectAuthed(alice.token);
      final replacedErr = await expectType(aliceOld, 'err');
      expect(replacedErr['d']['code'], 'AUTH_REPLACED');
      await aliceOld.expectClosed(4002);
      // 旧连接已被替换，不会再有旧计时器补发的 false。
      await Future<void>.delayed(typingTimeout + const Duration(milliseconds: 150));
      final types = await barrierTypes(bobClient, ts: 701);
      expect(types, isNot(contains('typing')));

      // 新连接发送 typing 正常广播并自动补发 false。
      aliceNew.send(
        'typing',
        id: 'rep-2',
        d: {'convId': convId, 'typing': true},
      );
      expect((await expectType(bobClient, 'typing'))['d']['typing'], true);
      expect((await expectType(bobClient, 'typing'))['d']['typing'], false);
    });
  });
}
