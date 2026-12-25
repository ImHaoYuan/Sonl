import 'dart:async';
import 'dart:io';

import '../../http/api_exception.dart';
import '../../services/conversation_service.dart';
import '../connection_registry.dart';
import '../frames.dart';

/// 已认证连接的输入状态帧处理器：`typing`（docs/protocol.md §4.4）。
///
/// - 校验会话成员身份，向会话内其他在线成员广播 `{convId, userId, typing}`；
/// - 最后一次 `typing=true` 后 [autoStopDelay] 自动补发一次 `typing=false`；
/// - 期间再次收到 `typing=true` 则重新计时；收到 `typing=false` 立即广播并取消计时；
/// - 连接断开/被替换时清理该连接尚未触发的计时器。
class TypingHandler {
  TypingHandler({
    required this.conversationService,
    required this.registry,
    this.autoStopDelay = const Duration(seconds: 3),
  });

  final ConversationService conversationService;
  final ConnectionRegistry registry;
  final Duration autoStopDelay;

  final Map<(WsConnection, String), Timer> _timers = {};
  bool _disposed = false;

  void handleTyping(WsConnection connection, WsFrame frame) {
    if (_disposed) return;
    try {
      final convRaw = frame.d['convId'];
      if (convRaw is! String || convRaw.trim().isEmpty) {
        throw ApiException.validation('convId 不能为空');
      }
      final convId = convRaw.trim();
      final typing = frame.d['typing'];
      if (typing is! bool) {
        throw ApiException.validation('typing 必须为布尔值');
      }
      conversationService.requireMember(convId, connection.userId);

      final key = (connection, convId);
      _timers.remove(key)?.cancel();
      if (typing) {
        _broadcast(convId, connection.userId, typing: true);
        _timers[key] = Timer(autoStopDelay, () {
          _timers.remove(key);
          if (_disposed) return;
          _broadcast(convId, connection.userId, typing: false);
        });
      } else {
        _broadcast(convId, connection.userId, typing: false);
      }
    } on ApiException catch (error) {
      connection.sendError(error.code, error.message, refId: frame.id);
    } catch (error, stackTrace) {
      stderr.writeln('[ERROR] WS typing 处理失败: $error\n$stackTrace');
      connection.sendError(
        'INTERNAL',
        '服务端内部错误，请稍后重试',
        refId: frame.id,
      );
    }
  }

  void _broadcast(String convId, String senderId, {required bool typing}) {
    if (_disposed) return;
    for (final memberId in conversationService.memberIds(convId)) {
      if (memberId == senderId) continue;
      registry.sendToUser(
        memberId,
        'typing',
        d: {'convId': convId, 'userId': senderId, 'typing': typing},
      );
    }
  }

  /// 连接断开或被替换时取消其全部未触发的自动补发计时器。
  void handleDisconnect(WsConnection connection) {
    final keys = _timers.keys
        .where((key) => identical(key.$1, connection))
        .toList(growable: false);
    for (final key in keys) {
      _timers.remove(key)?.cancel();
    }
  }

  /// 释放全部计时器（服务端关闭时调用）。
  void dispose() {
    _disposed = true;
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }
}
