import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/ws/ws_client.dart';
import '../../core/ws/ws_frame.dart';
import '../../data/repositories/conversation_repository.dart';
import 'chat_activity.dart';

/// 应用级状态供聊天页和 B 的好友列表共同监听。
///
/// `typing` 帧服务端已上线（docs/protocol.md §4.1），客户端默认启用发送。
final chatActivityProvider = Provider<ChatActivity>((ref) {
  final client = ref.watch(wsClientProvider);
  final activity = ChatActivity(
    transport: _WsActivityTransport(
      client,
      ref.watch(conversationRepositoryProvider),
    ),
  );
  final sub = client.frames.listen((frame) {
    activity.handleFrame(frame.type, frame.data);
  });
  ref.onDispose(() {
    unawaited(sub.cancel());
    activity.dispose();
  });
  return activity;
});

class _WsActivityTransport implements ChatActivityTransport {
  _WsActivityTransport(this.client, this.repository);

  final WsClient client;
  final ConversationRepository repository;

  @override
  Future<void> sendTyping(String convId, bool typing) async {
    if (convId.trim().isEmpty) return;
    client.sendFrame(
      WsFrame(
        type: 'typing',
        id: client.nextRequestId(),
        data: {'convId': convId, 'typing': typing},
      ),
    );
  }

  @override
  Future<void> sendRead(String convId, int seq) =>
      repository.markRead(convId, seq);
}
