import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/error_mapper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/decorations.dart';
import '../../core/widgets/cloud_header.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/auth_session.dart';
import '../../data/models/user.dart';
import '../auth/auth_controller.dart';

/// 我的页：展示当前用户，提供编辑资料、设置与组件库入口。
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AuthSession?> async = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: async.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => EmptyState(
          icon: Icons.cloud_off,
          title: '资料加载失败',
          description: error is AppException ? error.message : '请稍后重试',
          actionLabel: '重试',
          onAction: () => ref.invalidate(authControllerProvider),
        ),
        data: (AuthSession? session) => _ProfileBody(user: session?.user),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;
    final String? bio = user?.bio;

    return ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        CloudHeader(
          title: user?.nickname ?? '未登录',
          subtitle: user == null ? '请先登录' : '@${user!.username}',
          height: 180,
          child: Center(
            child: UserAvatar(
              name: user?.nickname ?? '?',
              avatar: user?.avatar,
              size: 72,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (bio != null && bio.isNotEmpty) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: tokens.card,
                    borderRadius: BorderRadius.circular(tokens.cardRadius),
                  ),
                  child: Text(bio, style: theme.textTheme.bodyMedium),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(tokens.cardRadius),
                  boxShadow: tokens.cardShadow,
                ),
                child: Material(
                  color: tokens.card,
                  borderRadius: BorderRadius.circular(tokens.cardRadius),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        leading: const Icon(Icons.edit_outlined),
                        title: const Text('编辑资料'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/profile/edit'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.settings_outlined),
                        title: const Text('设置'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/settings'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.widgets_outlined),
                        title: const Text('通用组件库'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/gallery'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
