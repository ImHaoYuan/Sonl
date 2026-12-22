import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/error_mapper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/decorations.dart';
import '../../core/utils/time_format.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/unread_badge.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/conversation.dart';
import '../../data/models/message.dart';
import 'conversation_providers.dart';

/// 会话列表（消息 Tab）：按最后消息时间倒序，含未读角标与下拉刷新。
class ConversationListPage extends ConsumerWidget {
  const ConversationListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Conversation>> async = ref.watch(
      conversationsProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('消息'),
        actions: <Widget>[
          IconButton(
            tooltip: '搜索',
            onPressed: () => context.push('/search'),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: '群聊',
            onPressed: () => context.push('/groups'),
            icon: const Icon(Icons.groups_outlined),
          ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => _refreshable(
          ref,
          EmptyState(
            icon: Icons.cloud_off,
            title: '会话加载失败',
            description: error is AppException ? error.message : '请稍后重试',
            actionLabel: '重试',
            onAction: () => ref.invalidate(conversationsProvider),
          ),
        ),
        data: (List<Conversation> conversations) {
          final List<Conversation> sorted = <Conversation>[...conversations]
            ..sort(
              (Conversation a, Conversation b) =>
                  b.lastMsgAt.compareTo(a.lastMsgAt),
            );
          if (sorted.isEmpty) {
            return _refreshable(
              ref,
              EmptyState(
                title: '还没有会话',
                description: '去联系人找好友聊聊吧',
                actionLabel: '去联系人',
                onAction: () => context.go('/contacts'),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: sorted.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const Divider(indent: 76),
              itemBuilder: (BuildContext context, int index) {
                return _ConversationTile(conversation: sorted[index]);
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(conversationsProvider);
    try {
      await ref.read(conversationsProvider.future);
    } on AppException {
      // 错误态由页面自行展示，下拉刷新只需结束动画。
    }
  }

  Widget _refreshable(WidgetRef ref, Widget child) {
    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(height: constraints.maxHeight, child: child),
          );
        },
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;

    return ListTile(
      onTap: () => context.push('/chat/${conversation.id}'),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      leading: UserAvatar(
        name: conversation.displayName,
        avatar: conversation.displayAvatar,
        size: 48,
      ),
      title: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              conversation.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
          ),
          Text(
            formatMessageTime(conversation.lastMsgAt),
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                _preview(conversation.lastMessage),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ),
            if (conversation.unread > 0) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              UnreadBadge(count: conversation.unread),
            ],
          ],
        ),
      ),
      tileColor: tokens.card,
    );
  }

  String _preview(Message? message) {
    if (message == null) {
      return '暂无消息';
    }
    if (message.type == MessageType.image) {
      return '[图片]';
    }
    return message.content;
  }
}
