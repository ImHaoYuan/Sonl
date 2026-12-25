import 'package:flutter/material.dart';

/// 由页面持有输入控制器，发送成功后清空。
class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSend,
    required this.canSend,
    this.offline = false,
    this.queuedCount = 0,
    this.onPickImage,
    this.uploadingImage = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;
  final bool canSend;
  final bool offline;
  final int queuedCount;
  final VoidCallback? onPickImage;
  final bool uploadingImage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (offline)
              Container(
                key: const ValueKey('offline-queue-hint'),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                color: colors.surfaceContainerHighest,
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 16,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        queuedCount > 0
                            ? '当前离线，$queuedCount 条消息排队中，恢复连接后自动发送'
                            : '当前离线，消息将排队并在恢复连接后自动发送',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (onPickImage != null) ...[
                    IconButton(
                      key: const ValueKey('pick-image'),
                      tooltip: '发送图片',
                      onPressed: uploadingImage ? null : onPickImage,
                      icon: uploadingImage
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.image_outlined),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: onChanged,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 2000,
                      decoration: InputDecoration(
                        hintText: '输入消息…',
                        counterText: '',
                        filled: true,
                        fillColor: colors.surfaceContainerHighest,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    key: const ValueKey('send-message'),
                    onPressed: canSend ? onSend : null,
                    tooltip: '发送',
                    icon: AnimatedScale(
                      scale: canSend ? 1 : 0.85,
                      duration: const Duration(milliseconds: 160),
                      child: const Icon(Icons.send_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
