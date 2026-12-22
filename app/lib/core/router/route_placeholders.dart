import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/decorations.dart';
import '../widgets/cloud_header.dart';
import '../widgets/empty_state.dart';

/// 聊天页占位：C 完成 `features/chat` 后替换此路由页面。
class ChatPlaceholderPage extends StatelessWidget {
  const ChatPlaceholderPage({required this.conversationId, super.key});

  final String conversationId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const CloudHeader(title: '聊天', showBackButton: true, height: 120),
            Expanded(
              child: EmptyState(
                icon: Icons.forum_outlined,
                title: '聊天页由 C 接入',
                description: '会话 $conversationId',
                actionLabel: '返回',
                onAction: () => context.pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 搜索页占位：D 完成 `features/search` 后替换此路由页面。
class SearchPlaceholderPage extends StatelessWidget {
  const SearchPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const CloudHeader(title: '搜索', showBackButton: true, height: 120),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: EmptyState(
                  icon: Icons.search_off,
                  title: '搜索页由 D 接入',
                  description: '全局搜索消息、联系人与群聊',
                  actionLabel: '返回',
                  onAction: () => context.pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
