import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonl/core/providers.dart';
import 'package:sonl/core/ws/ws_client.dart';
import 'package:sonl/core/ws/ws_socket.dart';
import 'package:sonl/data/repositories/conversation_repository.dart';
import 'package:sonl/features/chat/chat_activity_provider.dart';

class _FakeSocket implements WsSocket {
  final _ready = Completer<void>()..complete();
  final incoming = StreamController<dynamic>();
  final List<String> sent = [];

  @override
  Stream<dynamic> get stream => incoming.stream;

  @override
  Future<void> get ready => _ready.future;

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;

  @override
  void send(String data) => sent.add(data);

  @override
  Future<void> close([int? code, String? reason]) async {
    if (!incoming.isClosed) await incoming.close();
  }

  void push(Map<String, dynamic> frame) {
    if (!incoming.isClosed) incoming.add(jsonEncode(frame));
  }
}

class _FakeConversationRepository implements ConversationRepository {
  final readCalls = <(String, int)>[];

  @override
  Future<void> markRead(String convId, int seq) async {
    readCalls.add((convId, seq));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('默认启用 typing：Provider 发送 typing 帧并接收广播的输入状态', () async {
    late _FakeSocket socket;
    final client = WsClient(
      wsUrl: 'ws://localhost:8080/ws',
      tokenProvider: () async => 'jwt',
      connector: (_) {
        socket = _FakeSocket();
        return socket;
      },
    );
    final repo = _FakeConversationRepository();
    final container = ProviderContainer(
      overrides: [
        wsClientProvider.overrideWithValue(client),
        conversationRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);

    final connecting = client.connect();
    await Future<void>.delayed(Duration.zero);
    expect(socket.sent, isNotEmpty);
    final authFrame = jsonDecode(socket.sent.first) as Map<String, dynamic>;
    expect(authFrame['t'], 'auth');
    socket.push({
      't': 'auth.ok',
      'd': {'userId': 'usr_me', 'serverTime': 1},
    });
    await connecting;
    expect(client.state.isConnected, isTrue);

    final activity = container.read(chatActivityProvider);
    await activity.transport.sendTyping('conv_1', true);
    await activity.transport.sendTyping('conv_1', false);

    final typingFrames = socket.sent
        .map((raw) => jsonDecode(raw) as Map<String, dynamic>)
        .where((frame) => frame['t'] == 'typing')
        .toList();
    expect(typingFrames, hasLength(2));
    expect(typingFrames[0]['d'], {'convId': 'conv_1', 'typing': true});
    expect(typingFrames[1]['d'], {'convId': 'conv_1', 'typing': false});
    expect(typingFrames[0]['id'], isNotEmpty);

    socket.push({
      't': 'typing',
      'd': {'convId': 'conv_1', 'userId': 'usr_peer', 'typing': true},
    });
    await Future<void>.delayed(Duration.zero);
    expect(activity.typing.users('conv_1'), ['usr_peer']);

    await activity.transport.sendRead('conv_1', 5);
    expect(repo.readCalls, [('conv_1', 5)]);
    client.dispose();
  });
}
