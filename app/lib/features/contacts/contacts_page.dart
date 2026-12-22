import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/error_mapper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/conversation.dart';
import '../../data/models/friend_request.dart';
import '../../data/models/user.dart';
import '../../data/repositories/repository_providers.dart';
import 'contact_providers.dart';

/// 联系人页：好友列表（在线状态）+ 添加好友 / 申请入口。
class ContactsPage extends ConsumerWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<User>> async = ref.watch(friendsProvider);
    final FriendRequests? requests = ref.watch(friendRequestsProvider).value;
    final int pending = requests?.incoming.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('联系人'),
        actions: <Widget>[
          IconButton(
            tooltip: '好友申请',
            onPressed: () => context.push('/contacts/requests'),
            icon: Badge(
              isLabelVisible: pending > 0,
              label: Text('$pending'),
              child: const Icon(Icons.notifications_none),
            ),
          ),
          IconButton(
            tooltip: '添加好友',
            onPressed: () => context.push('/contacts/add'),
            icon: const Icon(Icons.person_add_alt_1_outlined),
          ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => _refreshable(
          ref,
          EmptyState(
            icon: Icons.cloud_off,
            title: '好友加载失败',
            description: error is AppException ? error.message : '请稍后重试',
            actionLabel: '重试',
            onAction: () => ref.invalidate(friendsProvider),
          ),
        ),
        data: (List<User> friends) {
          if (friends.isEmpty) {
            return _refreshable(
              ref,
              EmptyState(
                icon: Icons.people_outline,
                title: '还没有好友',
                description: '搜索用户名或昵称，添加第一位好友',
                actionLabel: '添加好友',
                onAction: () => context.push('/contacts/add'),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: friends.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const Divider(indent: 76),
              itemBuilder: (BuildContext context, int index) {
                final User friend = friends[index];
                return _FriendTile(friend: friend);
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(friendsProvider);
    try {
      await ref.read(friendsProvider.future);
    } on AppException {
      // 错误态由页面展示。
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

class _FriendTile extends ConsumerWidget {
  const _FriendTile({required this.friend});

  final User friend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;

    return ListTile(
      onTap: () => unawaited(_openChat(context, ref)),
      leading: UserAvatar(
        name: friend.nickname,
        avatar: friend.avatar,
        showOnlineDot: true,
        isOnline: friend.online,
      ),
      title: Text(friend.nickname, style: theme.textTheme.titleMedium),
      subtitle: Text(
        friend.online ? '在线' : '离线',
        style: theme.textTheme.bodySmall,
      ),
      trailing: Icon(Icons.chevron_right, color: tokens.textSecondary),
    );
  }

  Future<void> _openChat(BuildContext context, WidgetRef ref) async {
    try {
      final Conversation conversation = await ref
          .read(conversationRepositoryProvider)
          .create(
            type: ConversationType.single,
            memberIds: <String>[friend.id],
          );
      if (!context.mounted) {
        return;
      }
      unawaited(context.push('/chat/${conversation.id}'));
    } on AppException catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}
