import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/error_mapper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/conversation.dart';
import 'group_providers.dart';

/// 群聊列表：群名、成员数与创建群入口。
class GroupsPage extends ConsumerWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Conversation>> async = ref.watch(groupsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('群聊'),
        actions: <Widget>[
          IconButton(
            tooltip: '创建群聊',
            onPressed: () => context.push('/groups/create'),
            icon: const Icon(Icons.group_add_outlined),
          ),
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => _refreshable(
          ref,
          EmptyState(
            icon: Icons.cloud_off,
            title: '群聊加载失败',
            description: error is AppException ? error.message : '请稍后重试',
            actionLabel: '重试',
            onAction: () => ref.invalidate(groupsProvider),
          ),
        ),
        data: (List<Conversation> groups) {
          if (groups.isEmpty) {
            return _refreshable(
              ref,
              EmptyState(
                icon: Icons.groups_outlined,
                title: '还没有群聊',
                description: '创建一个群，把好友拉进来',
                actionLabel: '创建群聊',
                onAction: () => context.push('/groups/create'),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: groups.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const Divider(indent: 76),
              itemBuilder: (BuildContext context, int index) {
                return _GroupTile(group: groups[index]);
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(groupsProvider);
    try {
      await ref.read(groupsProvider.future);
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

class _GroupTile extends StatelessWidget {
  const _GroupTile({required this.group});

  final Conversation group;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;

    return ListTile(
      onTap: () => context.push('/chat/${group.id}'),
      leading: UserAvatar(name: group.displayName, avatar: group.displayAvatar),
      title: Text(group.displayName, style: theme.textTheme.titleMedium),
      subtitle: Text(
        '${group.members.length} 位成员',
        style: theme.textTheme.bodySmall,
      ),
      trailing: Icon(Icons.chevron_right, color: tokens.textSecondary),
    );
  }
}
