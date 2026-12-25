import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:shelf/shelf.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'package:sonl_server/app.dart';
import 'package:sonl_server/config.dart';
import 'package:sonl_server/db/schema.dart';
import 'package:sonl_server/http/api_exception.dart';

final Uint8List _pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M/wHwAF/gL+3M3f7wAAAABJRU5ErkJggg==',
);
final Uint8List _jpgBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2]);
final Uint8List _gifBytes = ascii.encode('GIF89a......');
final Uint8List _webpBytes = Uint8List.fromList([
  0x52, 0x49, 0x46, 0x46, 0x10, 0, 0, 0, 0x57, 0x45, 0x42, 0x50, 1, 2,
]);

List<int> _multipartBody(
  String boundary, {
  required String filename,
  required List<int> bytes,
  String contentType = 'image/png',
  String field = 'file',
}) {
  final head =
      '--$boundary\r\n'
      'Content-Disposition: form-data; name="$field"; filename="$filename"\r\n'
      'Content-Type: $contentType\r\n'
      '\r\n';
  final tail = '\r\n--$boundary--\r\n';
  return [
    ...utf8.encode(head),
    ...bytes,
    ...utf8.encode(tail),
  ];
}

void main() {
  late Directory tempDir;
  late Database db;
  late SonlApp app;
  late ServerConfig config;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('sonl_files_test_');
    config = ServerConfig(
      dbPath: ':memory:',
      uploadsDir: tempDir.path,
      jwtSecret: 'test-secret',
      jwtTtl: const Duration(days: 7),
    );
    db = sqlite3.openInMemory();
    initSchema(db);
    app = SonlApp(config: config, db: db);
  });

  tearDown(() async {
    await app.dispose();
    db.close();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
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
    expect(response.statusCode, 200);
    final body =
        jsonDecode(await response.readAsString()) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    return (
      token: data['token'] as String,
      userId: (data['user'] as Map<String, dynamic>)['id'] as String,
    );
  }

  Future<Response> upload(
    String token, {
    String boundary = 'sonl-boundary',
    String filename = 'photo.png',
    List<int>? bytes,
    String contentType = 'image/png',
    bool auth = true,
  }) async {
    return app.handler(
      Request(
        'POST',
        Uri.parse('http://localhost:8080/api/files'),
        headers: {
          'content-type': 'multipart/form-data; boundary=$boundary',
          if (auth) 'authorization': 'Bearer $token',
        },
        body: _multipartBody(
          boundary,
          filename: filename,
          bytes: bytes ?? _pngBytes,
          contentType: contentType,
        ),
      ),
    );
  }

  group('C6 文件上传与图片消息', () {
    test('上传 PNG 成功：落盘、静态访问与元数据查询可用，未登录被拒绝', () async {
      final user = await register('alice');
      final response = await upload(user.token);

      expect(response.statusCode, 200);
      final data = (jsonDecode(await response.readAsString())
              as Map<String, dynamic>)['data']
          as Map<String, dynamic>;
      expect(data['fileId'], startsWith('file_'));
      expect(data['url'], '/files/${data['fileId']}.png');
      expect(data['name'], 'photo.png');
      expect(data['size'], _pngBytes.length);
      expect(data['mime'], 'image/png');
      expect(data['createdAt'], isA<int>());

      final stored = File(
        '${tempDir.path}${Platform.pathSeparator}${data['fileId']}.png',
      );
      expect(stored.existsSync(), isTrue);
      expect(stored.readAsBytesSync(), _pngBytes);

      final staticResponse = await app.handler(
        Request(
          'GET',
          Uri.parse('http://localhost:8080${data['url']}'),
        ),
      );
      expect(staticResponse.statusCode, 200);
      expect(staticResponse.headers['content-type'], 'image/png');
      expect(
        Uint8List.fromList(await staticResponse.read().expand((c) => c).toList()),
        _pngBytes,
      );

      final meta = await app.handler(
        Request(
          'GET',
          Uri.parse('http://localhost:8080/api/files/${data['fileId']}'),
          headers: {'authorization': 'Bearer ${user.token}'},
        ),
      );
      expect(meta.statusCode, 200);
      final metaData = (jsonDecode(await meta.readAsString())
              as Map<String, dynamic>)['data']
          as Map<String, dynamic>;
      expect(metaData['fileId'], data['fileId']);
      expect(metaData['url'], data['url']);

      final missing = await app.handler(
        Request(
          'GET',
          Uri.parse('http://localhost:8080/api/files/file_0000000000000000'),
          headers: {'authorization': 'Bearer ${user.token}'},
        ),
      );
      expect(missing.statusCode, 404);
      expect(
        (jsonDecode(await missing.readAsString()) as Map<String, dynamic>)['code'],
        'NOT_FOUND',
      );

      final unauthUpload = await upload(user.token, auth: false);
      expect(unauthUpload.statusCode, 401);
      expect(
        (jsonDecode(await unauthUpload.readAsString())
            as Map<String, dynamic>)['code'],
        'AUTH_INVALID',
      );

      final badName = await app.handler(
        Request(
          'GET',
          Uri.parse('http://localhost:8080/files/..%2F..%2Fsonl.db'),
        ),
      );
      expect(badName.statusCode, 404);
    });

    test('校验扩展名、MIME、大小与魔数；支持 jpg/gif/webp', () async {
      final user = await register('alice');

      final txt = await upload(
        user.token,
        filename: 'note.txt',
        bytes: utf8.encode('hello'),
        contentType: 'text/plain',
      );
      expect(txt.statusCode, 400);
      expect(
        (jsonDecode(await txt.readAsString()) as Map<String, dynamic>)['code'],
        'VALIDATION_ERROR',
      );

      final spoof = await upload(user.token, filename: 'fake.jpg');
      expect(spoof.statusCode, 400);
      final spoofBody = jsonDecode(await spoof.readAsString())
          as Map<String, dynamic>;
      expect(spoofBody['message'], contains('文件内容与图片格式不匹配'));

      final tooLarge = Uint8List(5 * 1024 * 1024 + 1)
        ..setRange(0, _pngBytes.length, _pngBytes);
      final large = await upload(
        user.token,
        filename: 'big.png',
        bytes: tooLarge,
      );
      expect(large.statusCode, 400);
      expect(
        (jsonDecode(await large.readAsString())
            as Map<String, dynamic>)['message'],
        contains('5MB'),
      );

      for (final entry in <String, (List<int>, String)>{
        'a.jpg': (_jpgBytes, 'image/jpeg'),
        'a.gif': (_gifBytes, 'image/gif'),
        'a.webp': (_webpBytes, 'image/webp'),
      }.entries) {
        final ok = await upload(
          user.token,
          filename: entry.key,
          bytes: entry.value.$1,
          contentType: entry.value.$2,
        );
        expect(ok.statusCode, 200, reason: '${entry.key} 应允许上传');
        final data = (jsonDecode(await ok.readAsString())
                as Map<String, dynamic>)['data']
            as Map<String, dynamic>;
        expect(data['mime'], entry.value.$2);
        expect(data['url'], startsWith('/files/${data['fileId']}.'));
      }
    });

    test('图片消息 type=image 接受上传地址并拒绝非法 content/system 类型', () async {
      final alice = await register('alice');
      final bob = await register('bob');
      final now = DateTime.now().millisecondsSinceEpoch;
      db.execute(
        'INSERT INTO friendships (user_id, friend_id, created_at) VALUES (?, ?, ?)',
        [alice.userId, bob.userId, now],
      );
      db.execute(
        'INSERT INTO friendships (user_id, friend_id, created_at) VALUES (?, ?, ?)',
        [bob.userId, alice.userId, now],
      );
      final convId = app.conversationService.ensureSingleConversation(
        creatorId: alice.userId,
        peerId: bob.userId,
      );

      final response = await upload(alice.token, filename: 'cat.png');
      final fileData = (jsonDecode(await response.readAsString())
              as Map<String, dynamic>)['data']
          as Map<String, dynamic>;
      final url = fileData['url'] as String;

      final result = app.messageService.sendMessage(
        senderId: alice.userId,
        clientMsgId: 'img-1',
        convId: convId,
        type: 'image',
        content: url,
      );
      expect(result.message.type, 'image');
      expect(result.message.content, url);
      expect(result.message.toJson()['type'], 'image');
      expect(result.message.toJson()['content'], url);

      expect(
        () => app.messageService.sendMessage(
          senderId: alice.userId,
          clientMsgId: 'img-2',
          convId: convId,
          type: 'image',
          content: 'http://example.com/a.png',
        ),
        returnsNormally,
      );
      expect(
        () => app.messageService.sendMessage(
          senderId: alice.userId,
          clientMsgId: 'img-3',
          convId: convId,
          type: 'image',
          content: 'not-a-url',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', 'VALIDATION_ERROR'),
        ),
      );
      expect(
        () => app.messageService.sendMessage(
          senderId: alice.userId,
          clientMsgId: 'sys-1',
          convId: convId,
          type: 'system',
          content: '系统消息',
        ),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
