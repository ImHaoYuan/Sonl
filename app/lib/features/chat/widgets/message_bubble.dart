import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../../core/files/image_cache_service.dart';
import '../chat_message.dart';

/// 根据消息归属和发送状态显示气泡。
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    this.onRetry,
    this.showReceipt = false,
    this.isRead = false,
    this.imageCache,
  });

  final ChatMessage message;
  final VoidCallback? onRetry;
  final bool showReceipt;
  final bool isRead;

  /// 图片消息本地缓存；为空时降级为网络加载/占位。
  final ImageCacheService? imageCache;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: message.isMine
            ? Alignment.centerRight
            : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.78),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              crossAxisAlignment: message.isMine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: message.isImage
                      ? const EdgeInsets.all(4)
                      : const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                  decoration: BoxDecoration(
                    color: message.isMine
                        ? colors.primaryContainer
                        : colors.secondaryContainer,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(message.isMine ? 20 : 5),
                      bottomRight: Radius.circular(message.isMine ? 5 : 20),
                    ),
                  ),
                  child: message.isImage
                      ? ChatImageContent(
                          content: message.content,
                          imageCache: imageCache,
                        )
                      : Text(
                          message.content,
                          style: textTheme.bodyLarge?.copyWith(
                            color: message.isMine
                                ? colors.onPrimaryContainer
                                : colors.onSecondaryContainer,
                          ),
                        ),
                ),
                if (message.isMine && message.status == MessageStatus.sending)
                  Text('发送中…', style: textTheme.labelSmall),
                if (message.isMine && message.status == MessageStatus.queued)
                  Text(
                    '排队中…',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                if (message.isMine &&
                    message.status == MessageStatus.sent &&
                    showReceipt)
                  Text(
                    isRead ? '已读' : '已发送',
                    style: textTheme.labelSmall,
                  ),
                if (message.isMine && message.status == MessageStatus.failed)
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: Icon(
                      Icons.error_outline,
                      color: colors.error,
                      size: 16,
                    ),
                    label: Text(
                      '发送失败 · 重试',
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 图片消息内容：缓存命中直接显示，否则下载并写入缓存；加载中/失败有降级占位。
class ChatImageContent extends StatefulWidget {
  const ChatImageContent({
    super.key,
    required this.content,
    this.imageCache,
    this.size = 180,
  });

  final String content;
  final ImageCacheService? imageCache;
  final double size;

  @override
  State<ChatImageContent> createState() => _ChatImageContentState();
}

class _ChatImageContentState extends State<ChatImageContent> {
  Future<File>? _future;
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ChatImageContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.content != widget.content ||
        oldWidget.imageCache != widget.imageCache) {
      _load();
    }
  }

  void _load() {
    final future = widget.imageCache?.getImage(widget.content);
    // 预先挂载错误处理，避免快速失败时在 FutureBuilder 订阅前成为未捕获异常。
    future?.ignore();
    _future = future;
  }

  void _retry() {
    setState(() {
      _attempt++;
      _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cache = widget.imageCache;
    final colors = Theme.of(context).colorScheme;
    if (cache == null) {
      return _FallbackImage(
        size: widget.size,
        onRetry: _retry,
      );
    }
    return FutureBuilder<File>(
      key: ValueKey('image-$_attempt-${widget.content}'),
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _ImagePlaceholder(
            size: widget.size,
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.onSurfaceVariant,
              ),
            ),
          );
        }
        final file = snapshot.data;
        if (snapshot.hasError || file == null) {
          return _FallbackImage(size: widget.size, onRetry: _retry);
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: GestureDetector(
            onTap: () => _preview(context, file),
            child: Image.file(
              file,
              width: widget.size,
              height: widget.size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  _FallbackImage(size: widget.size, onRetry: _retry),
            ),
          ),
        );
      },
    );
  }

  void _preview(BuildContext context, File file) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: InteractiveViewer(
            child: Image.file(file, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.size, this.child});

  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _FallbackImage extends StatelessWidget {
  const _FallbackImage({required this.size, required this.onRetry});

  final double size;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return InkWell(
      onTap: onRetry,
      borderRadius: BorderRadius.circular(16),
      child: _ImagePlaceholder(
        size: size,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image_outlined, color: colors.onSurfaceVariant),
            const SizedBox(height: 6),
            Text(
              '图片加载失败 · 点击重试',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 非缓存场景的图片地址解析辅助（用于外部展示或调试）。
String resolveChatImageUrl(String content) => Env.resolveUrl(content);
