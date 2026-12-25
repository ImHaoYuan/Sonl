import 'package:flutter/material.dart';

import '../../features/chat/notifiers/chat_inbox.dart';
import '../../features/chat/notifiers/message_notice.dart';
import '../../rive/sonl_rive_view.dart';

/// 应用内新消息横幅：左侧 Rive 铃铛每次出现/换消息时触发 ring。
class InAppBanner extends StatefulWidget {
  const InAppBanner({super.key, required this.notice, required this.onTap});

  final MessageNotice notice;
  final VoidCallback onTap;

  @override
  State<InAppBanner> createState() => _InAppBannerState();
}

class _InAppBannerState extends State<InAppBanner> {
  int _ring = 1;

  @override
  void didUpdateWidget(covariant InAppBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.notice;
    final current = widget.notice;
    if (previous.messageKey != current.messageKey ||
        previous.convId != current.convId ||
        previous.title != current.title) {
      _ring++;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final notice = widget.notice;
    return Material(
      color: colors.primaryContainer,
      elevation: 4,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              SonlRiveView(
                asset: 'assets/rive/bell.riv',
                stateMachine: 'BellSM',
                inputName: 'ring',
                trigger: _ring,
                width: 32,
                height: 32,
                semanticLabel: '新消息提醒',
                fallback: Icon(
                  Icons.chat_bubble_outline,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      notice.title,
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      notice.preview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 放在应用导航区域上方，负责监听前后台并显示一条横幅。
class InboxBannerHost extends StatefulWidget {
  const InboxBannerHost({
    super.key,
    required this.inbox,
    required this.onOpenConversation,
    required this.child,
  });

  final ChatInbox inbox;
  final ValueChanged<String> onOpenConversation;
  final Widget child;

  @override
  State<InboxBannerHost> createState() => _InboxBannerHostState();
}

class _InboxBannerHostState extends State<InboxBannerHost>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.inbox.localNotifier.initialize((id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onOpenConversation(id);
      });
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) widget.inbox.setForeground(true);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      widget.inbox.setForeground(false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.inbox,
    builder: (context, _) {
      final notice = widget.inbox.banner;
      return Stack(
        children: [
          widget.child,
          if (notice != null)
            Positioned(
              top: 0,
              left: 12,
              right: 12,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: InAppBanner(
                    notice: notice,
                    onTap: () {
                      widget.inbox.dismissBanner();
                      widget.onOpenConversation(notice.convId);
                    },
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
