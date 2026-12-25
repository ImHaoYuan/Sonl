import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonl/core/files/image_cache_service.dart';
import 'package:sonl/core/files/image_validation.dart';
import 'package:sonl/features/chat/chat_controller.dart';
import 'package:sonl/features/chat/chat_message.dart';
import 'package:sonl/features/chat/chat_page.dart';
import 'package:sonl/features/chat/chat_transport.dart';
import 'package:sonl/features/chat/mock_chat_transport.dart';
import 'package:sonl/features/chat/mock_connection_controller.dart';
import 'package:sonl/features/chat/widgets/message_bubble.dart';

final List<int> _pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M/wHwAF/gL+3M3f7wAAAABJRU5ErkJggg==',
);

class _FailingCache extends ImageCacheService {
  int attempts = 0;

  @override
  Future<File> getImage(String content) async {
    attempts++;
    throw StateError('下载失败');
  }
}

class _RecordingTransport implements ChatTransport {
  final _events = StreamController<ChatEvent>.broadcast(sync: true);
  final List<ChatMessage> sent = [];

  @override
  Stream<ChatEvent> get events => _events.stream;

  @override
  Future<ChatAck> send(String convId, ChatMessage message) async {
    sent.add(message);
    return ChatAck(
      clientMsgId: message.clientMsgId ?? message.id,
      messageId: 'msg_${sent.length}',
      seq: sent.length,
      createdAt: DateTime.fromMillisecondsSinceEpoch(1000 + sent.length),
    );
  }

  @override
  void dispose() {
    unawaited(_events.close());
  }
}

void main() {
  group('图片缓存与校验', () {
    test('按 URL 文件名缓存并去重，超过上限淘汰最旧文件', () async {
      final dir = Directory.systemTemp.createTempSync('sonl_cache_test_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      var downloads = 0;
      final cache = ImageCacheService(
        directory: dir,
        maxBytes: 10,
        download: (url) async {
          downloads++;
          await Future<void>.delayed(const Duration(milliseconds: 5));
          return List<int>.filled(6, url.hashCode & 0xff);
        },
        resolveUrl: (path) => path,
      );

      final first = await Future.wait([
        cache.getImage('http://host/files/file_a.png'),
        cache.getImage('http://host/files/file_a.png'),
      ]);
      expect(first[0].path, first[1].path);
      expect(downloads, 1);
      expect(File('${dir.path}${Platform.pathSeparator}file_a.png').existsSync(), isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 30));
      final second = await cache.getImage('/files/file_b.png');
      expect(second.existsSync(), isTrue);
      expect(downloads, 2);
      // 两个 6 字节文件超过 10 字节上限，较旧的 a 被清理，保留新写入的 b。
      expect(File('${dir.path}${Platform.pathSeparator}file_a.png').existsSync(), isFalse);
      expect(File('${dir.path}${Platform.pathSeparator}file_b.png').existsSync(), isTrue);
    });

    test('缓存下载失败抛出异常且不留下目标文件', () async {
      final dir = Directory.systemTemp.createTempSync('sonl_cache_err_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final cache = ImageCacheService(
        directory: dir,
        download: (_) async => throw StateError('网络不可用'),
        resolveUrl: (path) => path,
      );
      await expectLater(
        cache.getImage('/files/file_err.png'),
        throwsA(isA<StateError>()),
      );
      expect(
        File('${dir.path}${Platform.pathSeparator}file_err.png').existsSync(),
        isFalse,
      );
    });

    test('客户端图片预校验：类型、空文件与 5MB 上限', () async {
      final dir = Directory.systemTemp.createTempSync('sonl_validate_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      File make(String name, int size) =>
          File('${dir.path}${Platform.pathSeparator}$name')
            ..writeAsBytesSync(List<int>.filled(size, 0));

      expect(validateChatImageFile(make('ok.png', 10)), isNull);
      expect(validateChatImageFile(make('ok.jpeg', 10)), isNull);
      expect(validateChatImageFile(make('note.txt', 10)), contains('仅支持'));
      expect(validateChatImageFile(make('empty.png', 0)), isNotNull);
      expect(
        validateChatImageFile(make('big.png', kMaxChatImageBytes + 1)),
        contains('5MB'),
      );
      expect(
        validateChatImageFile(
          File('${dir.path}${Platform.pathSeparator}missing.png'),
        ),
        contains('不存在'),
      );
    });
  });

  group('离线排队发送', () {
    test('断网时发送进入 queued，恢复后按序发送并确认', () async {
      final connection = MockConnectionController(
        offlineDuration: const Duration(minutes: 5),
        connectingDuration: const Duration(minutes: 5),
      );
      final transport = MockChatTransport(
        delay: const Duration(milliseconds: 5),
        connection: connection,
      );
      final queued = <ChatMessage>[];
      final controller = ChatController(
        convId: 'conv_1',
        transport: transport,
        onQueued: queued.add,
      );

      connection.simulateDisconnect();
      expect(controller.isOnline, isFalse);
      expect(controller.send('第一条'), isTrue);
      expect(controller.send('第二条'), isTrue);
      expect(
        controller.messages.map((m) => m.status),
        [MessageStatus.queued, MessageStatus.queued],
      );
      expect(controller.queuedCount, 2);
      expect(queued, hasLength(2));

      connection.restore();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(
        controller.messages.map((m) => m.status),
        [MessageStatus.sent, MessageStatus.sent],
      );
      expect(
        controller.messages.map((m) => m.content),
        ['第一条', '第二条'],
      );
      expect(
        controller.messages.map((m) => m.seq),
        [101, 102],
      );
      expect(controller.queuedCount, 0);
      controller.dispose();
    });

    test('离线重试失败消息回到 queued，恢复后重新发送', () async {
      final connection = MockConnectionController(
        offlineDuration: const Duration(minutes: 5),
        connectingDuration: const Duration(minutes: 5),
      );
      final transport = MockChatTransport(
        delay: const Duration(milliseconds: 5),
        connection: connection,
      );
      final queued = <ChatMessage>[];
      final failed = <ChatMessage>[];
      final controller = ChatController(
        convId: 'conv_1',
        transport: transport,
        onQueued: queued.add,
        onFailed: failed.add,
      );

      transport.failNextSend();
      expect(controller.send('会失败'), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(failed, hasLength(1));
      final failedId = failed.single.id;
      expect(controller.messages.single.status, MessageStatus.failed);

      connection.simulateDisconnect();
      controller.retry(failedId);
      expect(controller.messages.single.status, MessageStatus.queued);
      expect(queued, hasLength(1));

      connection.restore();
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(controller.messages.single.status, MessageStatus.sent);
      controller.dispose();
    });

    testWidgets('聊天页离线提示与排队气泡，恢复后提示消失', (tester) async {
      final connection = MockConnectionController(
        offlineDuration: const Duration(minutes: 5),
        connectingDuration: const Duration(minutes: 5),
      );
      final transport = MockChatTransport(
        delay: const Duration(milliseconds: 10),
        connection: connection,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: ChatPage(
            convId: 'conv_offline',
            initialMessages: const [],
            enableSendAnimation: false,
            createTransport: () => transport,
          ),
        ),
      );
      expect(find.byKey(const ValueKey('offline-queue-hint')), findsNothing);

      connection.simulateDisconnect();
      await tester.pump();
      expect(find.byKey(const ValueKey('offline-queue-hint')), findsOneWidget);
      expect(
        find.textContaining('当前离线，消息将排队'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), '断网消息');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('send-message')));
      await tester.pump();
      expect(find.text('排队中…'), findsOneWidget);
      expect(find.textContaining('1 条消息排队中'), findsOneWidget);

      connection.restore();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pump();
      expect(find.text('排队中…'), findsNothing);
      expect(find.byKey(const ValueKey('offline-queue-hint')), findsNothing);
      expect(find.text('已发送'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('图片消息展示与发送', () {
    testWidgets('图片气泡命中缓存显示图片，失败时展示降级并可重试', (
      tester,
    ) async {
      final dir = Directory.systemTemp.createTempSync('sonl_bubble_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final file = File('${dir.path}${Platform.pathSeparator}file_abc.png')
        ..writeAsBytesSync(_pngBytes);
      final cache = ImageCacheService(
        directory: dir,
        download: (_) async => throw StateError('不应触发下载'),
        resolveUrl: (path) => path,
      );
      final message = ChatMessage(
        id: 'm1',
        type: 'image',
        content: '/files/file_abc.png',
        createdAt: DateTime(2026, 1, 1),
        isMine: true,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageBubble(message: message, imageCache: cache),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(ChatImageContent), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(file.existsSync(), isTrue);
      expect(find.text('图片加载失败 · 点击重试'), findsNothing);

      final failing = _FailingCache();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageBubble(message: message, imageCache: failing),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('图片加载失败 · 点击重试'), findsOneWidget);
      expect(failing.attempts, 1);
      await tester.tap(find.text('图片加载失败 · 点击重试'));
      await tester.pump();
      expect(failing.attempts, 2);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('选择并上传图片后发送 type=image 消息并展示', (tester) async {
      final dir = Directory.systemTemp.createTempSync('sonl_pick_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      final picked = File('${dir.path}${Platform.pathSeparator}pick.png')
        ..writeAsBytesSync(_pngBytes);
      final cacheDir = Directory('${dir.path}${Platform.pathSeparator}cache')
        ..createSync(recursive: true);
      File(
        '${cacheDir.path}${Platform.pathSeparator}file_up.png',
      ).writeAsBytesSync(_pngBytes);
      final cache = ImageCacheService(
        directory: cacheDir,
        download: (_) async => throw StateError('应命中缓存'),
        resolveUrl: (path) => path,
      );
      final transport = _RecordingTransport();
      await tester.pumpWidget(
        MaterialApp(
          home: ChatPage(
            convId: 'conv_img',
            initialMessages: const [],
            enableSendAnimation: false,
            createTransport: () => transport,
            pickImage: () async => picked,
            uploadImage: (_) async => '/files/file_up.png',
            imageCache: cache,
          ),
        ),
      );

      expect(find.byKey(const ValueKey('pick-image')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pick-image')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump();

      expect(transport.sent, hasLength(1));
      expect(transport.sent.single.type, 'image');
      expect(transport.sent.single.content, '/files/file_up.png');
      expect(find.byType(ChatImageContent), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
