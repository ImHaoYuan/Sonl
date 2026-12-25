import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'chat_message.dart';
import 'chat_transport.dart';

typedef ChatMessageHook = void Function(ChatMessage message);
typedef ChatAckHook = void Function(ChatMessage message, ChatAck ack);

/// 管理消息列表和发送状态，页面通过监听变化刷新。
///
/// 传输层实现 [ChatConnectionAware] 时，离线状态发送的文本消息以
/// [MessageStatus.queued] 入队，恢复在线后按序发送；失败消息支持重试。
class ChatController extends ChangeNotifier {
  ChatController({
    required this.convId,
    required this.transport,
    List<ChatMessage>? initialMessages,
    String Function()? createId,
    this.onSending,
    this.onQueued,
    this.onAcked,
    this.onFailed,
    this.onReceived,
  }) : _messages = List.of(initialMessages ?? const []),
       _createId = createId ?? _uuid {
    _subscription = transport.events.listen(_handleEvent);
    final aware = transport is ChatConnectionAware
        ? transport as ChatConnectionAware
        : null;
    _connection = aware?.transportConnection;
    _connection?.addListener(_onConnectionChanged);
    if (_messages.any((m) => m.status == MessageStatus.queued)) {
      scheduleMicrotask(() => unawaited(_flushQueued()));
    }
  }

  /// 本地落库钩子：乐观插入、离线排队、确认、失败与收到消息。
  final ChatMessageHook? onSending;
  final ChatMessageHook? onQueued;
  final ChatAckHook? onAcked;
  final ChatMessageHook? onFailed;
  final ChatMessageHook? onReceived;

  final String convId;
  final ChatTransport transport;
  final List<ChatMessage> _messages;
  final String Function() _createId;
  late final StreamSubscription<ChatEvent> _subscription;
  Listenable? _connection;
  bool _flushing = false;
  bool _disposed = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  /// 传输层当前是否在线；未实现 [ChatConnectionAware] 的传输视为在线。
  bool get isOnline {
    final aware = transport is ChatConnectionAware
        ? transport as ChatConnectionAware
        : null;
    return aware?.isTransportOnline ?? true;
  }

  /// 当前处于离线排队状态的消息数。
  int get queuedCount =>
      _messages.where((m) => m.status == MessageStatus.queued).length;

  /// 历史页只合并消息，不触发新消息落库或发送回调。
  int prependHistory(Iterable<ChatMessage> history) {
    if (_disposed) return 0;
    final ids = <String>{
      for (final m in _messages) ...[
        m.id,
        if (m.clientMsgId != null) m.clientMsgId!,
        if (m.serverId != null) m.serverId!,
      ],
    };
    final added = <ChatMessage>[];
    for (final m in history) {
      if (ids.contains(m.id) ||
          (m.clientMsgId != null && ids.contains(m.clientMsgId)) ||
          (m.serverId != null && ids.contains(m.serverId))) {
        continue;
      }
      ids.addAll([
        m.id,
        if (m.clientMsgId != null) m.clientMsgId!,
        if (m.serverId != null) m.serverId!,
      ]);
      added.add(m);
    }
    added.sort((a, b) => (a.seq ?? 0).compareTo(b.seq ?? 0));
    if (added.isNotEmpty) {
      _messages.insertAll(0, added);
      notifyListeners();
    }
    return added.length;
  }

  /// 应用级消息入口已分发到当前会话时调用。
  void receiveMessage(ChatMessage message) =>
      _handleEvent(IncomingMessage(message));

  /// 返回是否接受了输入，接受后立即插入发送中/排队中的气泡。
  ///
  /// [type] 默认 `text`；`image` 的 [input] 为上传后的文件地址（不裁剪、不限制长度）。
  bool send(String input, {String type = 'text'}) {
    if (_disposed) return false;
    final String content;
    if (type == 'image') {
      content = input.trim();
      if (content.isEmpty) return false;
    } else {
      content = input.trim();
      if (content.isEmpty || content.length > 2000) return false;
    }
    final id = _createId();
    final online = isOnline;
    final message = ChatMessage(
      id: id,
      type: type,
      clientMsgId: id,
      content: content,
      createdAt: DateTime.now(),
      isMine: true,
      status: online ? MessageStatus.sending : MessageStatus.queued,
    );
    _messages.add(message);
    if (online) {
      _invoke(() => onSending?.call(message));
    } else {
      _invoke(() => onQueued?.call(message));
    }
    notifyListeners();
    if (online) {
      unawaited(_deliver(message));
    } else {
      unawaited(_flushQueued());
    }
    return true;
  }

  void retry(String id) {
    if (_disposed) return;
    final index = _messages.indexWhere((m) => m.id == id);
    if (index < 0) return;
    final current = _messages[index];
    if (current.status != MessageStatus.failed &&
        current.status != MessageStatus.queued) {
      return;
    }
    if (!isOnline) {
      if (current.status == MessageStatus.queued) return;
      final queued = current.copyWith(status: MessageStatus.queued);
      _messages[index] = queued;
      _invoke(() => onQueued?.call(queued));
      notifyListeners();
      return;
    }
    final message = current.copyWith(status: MessageStatus.sending);
    _messages[index] = message;
    _invoke(() => onSending?.call(message));
    notifyListeners();
    unawaited(_deliver(message));
  }

  void _onConnectionChanged() {
    if (_disposed) return;
    if (isOnline) {
      unawaited(_flushQueued());
    }
    notifyListeners();
  }

  /// 按列表顺序逐个发送排队消息；任一失败即停止，保留其余排队状态。
  Future<void> _flushQueued() async {
    if (_disposed || _flushing || !isOnline) return;
    _flushing = true;
    try {
      while (!_disposed && isOnline) {
        final index = _messages.indexWhere(
          (m) => m.status == MessageStatus.queued,
        );
        if (index < 0) break;
        final message = _messages[index].copyWith(
          status: MessageStatus.sending,
        );
        _messages[index] = message;
        _invoke(() => onSending?.call(message));
        notifyListeners();
        final ok = await _deliver(message);
        if (!ok) break;
      }
    } finally {
      _flushing = false;
    }
  }

  Future<bool> _deliver(ChatMessage message) async {
    try {
      final ack = await transport.send(convId, message);
      if (!_disposed) _applyAck(ack);
      return true;
    } catch (_) {
      if (_disposed) return false;
      final index = _messages.indexWhere((m) => m.id == message.id);
      if (index >= 0 && _messages[index].status == MessageStatus.sending) {
        _messages[index] = _messages[index].copyWith(
          status: MessageStatus.failed,
        );
        final failed = _messages[index];
        _invoke(() => onFailed?.call(failed));
        notifyListeners();
      }
      return false;
    }
  }

  void _applyAck(ChatAck ack) {
    final index = _messages.indexWhere(
      (m) => m.isMine && m.clientMsgId == ack.clientMsgId,
    );
    if (index < 0 || _messages[index].status == MessageStatus.sent) return;
    _messages[index] = _messages[index].copyWith(
      status: MessageStatus.sent,
      serverId: ack.messageId,
      seq: ack.seq,
      createdAt: ack.createdAt,
    );
    final acked = _messages[index];
    _invoke(() => onAcked?.call(acked, ack));
    notifyListeners();
  }

  void _invoke(void Function()? callback) {
    if (callback == null) return;
    try {
      callback();
    } catch (_) {
      // 本地持久化等副作用失败不影响聊天状态。
    }
  }

  void _handleEvent(ChatEvent event) {
    if (_disposed) return;
    switch (event) {
      case RepeatedAck(:final ack):
        _applyAck(ack);
      case IncomingMessage(:final message):
        final exists = _messages.any(
          (m) =>
              m.id == message.id ||
              (message.clientMsgId != null &&
                  m.clientMsgId == message.clientMsgId) ||
              (message.serverId != null && m.serverId == message.serverId),
        );
        if (!exists) {
          _messages.add(message);
          _invoke(() => onReceived?.call(message));
          notifyListeners();
        }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _connection?.removeListener(_onConnectionChanged);
    _connection = null;
    unawaited(_subscription.cancel());
    transport.dispose();
    super.dispose();
  }

  static final _random = Random();

  static String _uuid() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
