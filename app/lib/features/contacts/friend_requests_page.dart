import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/error_mapper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/decorations.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/friend_request.dart';
import '../../data/repositories/repository_providers.dart';
import '../home/conversation_providers.dart';
import 'contact_providers.dart';

/// 好友申请页：查看收到的申请并同意/拒绝。
class FriendRequestsPage extends ConsumerWidget {
  const FriendRequestsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<FriendRequests> async = ref.watch(friendRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('好友申请')),
      body: async.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => EmptyState(
          icon: Icons.cloud_off,
          title: '申请加载失败',
          description: error is AppException ? error.message : '请稍后重试',
          actionLabel: '重试',
          onAction: () => ref.invalidate(friendRequestsProvider),
        ),
        data: (FriendRequests requests) {
          if (requests.incoming.isEmpty) {
            return const EmptyState(
              icon: Icons.mark_email_read_outlined,
              title: '暂无好友申请',
              description: '收到申请后会出现在这里',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: requests.incoming.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              return _RequestCard(request: requests.incoming[index]);
            },
          );
        },
      ),
    );
  }
}

class _RequestCard extends ConsumerStatefulWidget {
  const _RequestCard({required this.request});

  final FriendRequest request;

  @override
  ConsumerState<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends ConsumerState<_RequestCard> {
  bool _submitting = false;

  Future<void> _handle(bool accept) async {
    setState(() => _submitting = true);
    try {
      if (accept) {
        await ref
            .read(friendRepositoryProvider)
            .acceptRequest(widget.request.id);
        ref.invalidate(friendRequestsProvider);
        ref.invalidate(friendsProvider);
        ref.invalidate(conversationsProvider);
      } else {
        await ref
            .read(friendRepositoryProvider)
            .rejectRequest(widget.request.id);
        ref.invalidate(friendRequestsProvider);
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(accept ? '已同意好友申请' : '已拒绝好友申请')));
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;
    final FriendRequest request = widget.request;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
      ),
      child: Row(
        children: <Widget>[
          UserAvatar(
            name: request.fromUser?.nickname ?? '好友',
            avatar: request.fromUser?.avatar,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  request.fromUser?.nickname ?? '好友申请',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  request.message ?? '请求加你为好友',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (_submitting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            )
          else
            Row(
              children: <Widget>[
                TextButton(
                  onPressed: () => _handle(false),
                  child: const Text('拒绝'),
                ),
                const SizedBox(width: AppSpacing.xs),
                FilledButton(
                  onPressed: () => _handle(true),
                  child: const Text('同意'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
