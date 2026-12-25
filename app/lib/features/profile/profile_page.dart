import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/error_mapper.dart';
import '../../core/providers.dart';
import '../../core/theme/decorations.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/user.dart';
import '../auth/auth_controller.dart';

/// “我的”Tab：个人资料卡（头像/昵称/用户名/签名）+ 编辑资料与设置入口。
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  User? _user;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_user == null && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final user = await ref.read(userRepositoryProvider).getMe();
      ref.read(authControllerProvider.notifier).updateCurrentUser(user);
      if (!mounted) return;
      setState(() {
        _user = user;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '个人资料加载失败';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authControllerProvider).user;
    final user = _user ?? authUser;
    if (user == null) {
      if (_loading) {
        return const LoadingView(message: '正在加载个人资料…');
      }
      return ErrorRetryView(
        message: _error ?? '个人资料加载失败',
        onRetry: () => unawaited(_load()),
      );
    }
    final theme = Theme.of(context);
    final bio = user.bio?.trim() ?? '';
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  UserAvatar(
                    name: user.displayName,
                    avatar: user.avatar,
                    radius: 44,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    user.displayName,
                    key: const ValueKey('profile-nickname'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '@${user.username}',
                    key: const ValueKey('profile-username'),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    bio.isEmpty ? '还没有个性签名' : bio,
                    key: const ValueKey('profile-bio'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: bio.isEmpty
                          ? theme.colorScheme.onSurfaceVariant
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      key: const ValueKey('profile-edit'),
                      onPressed: () => context.push('/profile/edit'),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('编辑资料'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('profile-settings'),
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('设置'),
                  subtitle: const Text('提示音、深色模式、通知权限'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings'),
                ),
                const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                ListTile(
                  key: const ValueKey('profile-groups'),
                  leading: const Icon(Icons.group_outlined),
                  title: const Text('群聊'),
                  subtitle: const Text('查看我加入的群与创建群聊'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/groups'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
